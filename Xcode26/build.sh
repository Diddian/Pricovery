#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")/.."
root=$PWD
if [[ $(uname -s) != Darwin ]]; then echo "Run on a Mac with full Xcode 26.6." >&2; exit 1; fi
rev=$(git rev-parse HEAD)
if [[ -z "$DEVELOPER_DIR" ]]; then
  for x in /Applications/Xcode*.app/Contents/Developer; do
    if [[ -x "$x/usr/bin/xcodebuild" ]] && DEVELOPER_DIR="$x" "$x/usr/bin/xcodebuild" -version | grep -q '^Xcode 26\.6'; then
      export DEVELOPER_DIR="$x"
      break
    fi
  done
fi
xcodebuild -version | grep -E '^Xcode 26\.6([. ]|$)' || { echo "Select Xcode 26.6 via DEVELOPER_DIR."; exit 1; }
xcrun --sdk iphoneos --show-sdk-version
python3 -c 'import sys; assert sys.version_info >= (3,10), "Use Python 3.10+ for the host tools"'
python3 -m pip --version
work=$(mktemp -d "$TMPDIR/pricovery.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
git clone --quiet --no-checkout --no-hardlinks "$root" "$work/src"
cd "$work/src"
git checkout -q --detach "$rev"
python3 Xcode26/prepare.py --project
plutil -lint Palladium.xcodeproj/project.pbxproj
python3 Xcode26/prepare.py --dependencies
xcodebuild -project Palladium.xcodeproj -scheme Palladium -resolvePackageDependencies
zsh build_ipa.sh
mkdir -p "$HOME/Downloads"
for file in build/Pricovery-*.ipa; do
  test -s "$file"
  dest="$HOME/Downloads/$(basename "$file")"
  if [[ -e "$dest" ]]; then dest="$HOME/Downloads/$(date +%Y%m%d-%H%M%S)-$(basename "$file")"; fi
  cp -n "$file" "$dest"
  cmp "$file" "$dest"
  shasum -a 256 "$dest"
done
