#!/bin/zsh
set -e  # Exit immediately if a command fails

# -----------------------------
# Configuration
# -----------------------------
PROJECT_NAME="Palladium"
SCHEME_NAME="Palladium"
APP_NAME="Pricovery"
BUILD_DIR="build"
XCODEBUILD_OVERRIDES=()

HEAD_TAG=$(git tag --points-at HEAD --sort=-v:refname | head -n 1)
if [ -n "$HEAD_TAG" ]; then
  BUILD_REF="$HEAD_TAG"
  echo "📦 Using tag on current commit for IPA name: ${BUILD_REF}"
else
  BUILD_REF=$(git rev-parse --short HEAD)
  echo "📦 Current commit has no tag, using commit for IPA name: ${BUILD_REF}"
fi

APP_BUILD=""
# The Xcode 26 adapter converts the original JSON project into a native pbxproj
# and moves the original. Read whichever format is actually present and reject
# disagreement when both are available (including Debug/Release differences).
for project_file in "$PROJECT_NAME.xcodeproj/project.xcproj" "$PROJECT_NAME.xcodeproj/project.pbxproj"; do
  [[ -f "$project_file" ]] || continue
  case "$project_file" in
    *.xcproj) candidate=$(sed -nE 's/^[[:space:]]*"APP_BUILD":[[:space:]]*"([0-9]+)".*/\1/p' "$project_file" | sort -u) ;;
    *.pbxproj) candidate=$(sed -nE 's/^[[:space:]]*APP_BUILD[[:space:]]*=[[:space:]]*([0-9]+);[[:space:]]*$/\1/p' "$project_file" | sort -u) ;;
  esac
  if [[ "$candidate" != <-> || ( -n "$APP_BUILD" && "$APP_BUILD" != "$candidate" ) ]]; then
    echo "Missing, invalid or conflicting app build number: $project_file" >&2
    exit 1
  fi
  APP_BUILD="$candidate"
done
if [[ "$APP_BUILD" != <-> ]]; then
  echo "Could not read the app build number from the project." >&2
  exit 1
fi
IPA_NAME="Pricovery-Build-${APP_BUILD}-${BUILD_REF}.ipa"
echo "📦 IPA will be named: ${IPA_NAME}"

# -----------------------------
# Detect SDK
# -----------------------------
echo "🔍 Detecting available iOS SDKs..."
AVAILABLE_SDKS=$(xcodebuild -showsdks | grep iphoneos | awk '{print $NF}')

if echo "$AVAILABLE_SDKS" | grep -q "17"; then
  SDK="iphoneos17.0"
else
  SDK=$(echo "$AVAILABLE_SDKS" | sort -V | tail -n 1)
fi

echo "✅ Using SDK: $SDK"

# Ensure Python extension frameworks are not codesigned in unsigned IPA builds.
export PALLADIUM_DISABLE_PYTHON_DYLIB_CODESIGN=1

# -----------------------------
# Clean build directory
# -----------------------------
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# -----------------------------
# Build
# -----------------------------
echo "--- Building project ---"
xcodebuild clean build \
  -project "$PROJECT_NAME.xcodeproj" \
  -scheme "$SCHEME_NAME" \
  -configuration Release \
  -destination "generic/platform=iOS" \
  -sdk "$SDK" \
  "${XCODEBUILD_OVERRIDES[@]}" \
  PALLADIUM_DISABLE_PYTHON_DYLIB_CODESIGN=1 \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO || { echo "❌ Build failed"; exit 1; }

# -----------------------------
# Archive
# -----------------------------
echo "--- Archiving project ---"
xcodebuild archive \
  -project "$PROJECT_NAME.xcodeproj" \
  -scheme "$SCHEME_NAME" \
  -configuration Release \
  -archivePath "$BUILD_DIR/archive.xcarchive" \
  -destination "generic/platform=iOS" \
  -sdk "$SDK" \
  "${XCODEBUILD_OVERRIDES[@]}" \
  PALLADIUM_DISABLE_PYTHON_DYLIB_CODESIGN=1 \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO || { echo "❌ Archive failed"; exit 1; }

# -----------------------------
# Verify archive contents
# -----------------------------
APP_PATH="$BUILD_DIR/archive.xcarchive/Products/Applications/$APP_NAME.app"
if [ ! -d "$APP_PATH" ]; then
  echo "❌ Missing .app file in archive!"
  exit 1
fi

# -----------------------------
# Package IPA
# -----------------------------
echo "--- Packaging IPA ---"
IPA_PATH="$BUILD_DIR/${IPA_NAME}"
mkdir -p "$BUILD_DIR/Payload"
cp -R "$APP_PATH" "$BUILD_DIR/Payload/"
python3 scripts/pricovery_filters.py "$BUILD_DIR/Payload/$APP_NAME.app/PricoveryFilters"
# Include the pure Python extractor on first launch, before any manual package install.
PKGS="$BUILD_DIR/Payload/$APP_NAME.app/python-packages"
if [ ! -f "$PKGS/yt_dlp/__init__.py" ]; then
  python3 -m pip install --no-deps --no-compile --only-binary=:all: --target "$PKGS" yt-dlp==2026.8.19
fi
cd "$BUILD_DIR"
zip -qr "${IPA_NAME}" Payload || { echo "❌ IPA creation failed"; exit 1; }
cd ..
rm -rf "$BUILD_DIR/Payload"

python3 scripts/verify_pricovery_ipa.py "$IPA_PATH"
echo "✅ Unsigned IPA created at: $IPA_PATH"
