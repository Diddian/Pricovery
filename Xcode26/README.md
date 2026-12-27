# Local unsigned IPA with Xcode 26.6

From the repository root on the discover branch, run `bash Xcode26/build.sh`. Install full Xcode 26.6 with its iOS SDK, complete first launch, and put Python 3.10+ with pip on PATH. Use the universal Xcode download on Intel. The host Python is separate from the embedded iOS Python 3.15 runtime. If needed, set DEVELOPER_DIR to your Xcode 26.6 Contents/Developer directory for this command only.

The script builds committed HEAD in a temporary clone, downloads the release dependencies with digest checks, uses the shared scheme, and runs build_ipa.sh with its existing package checks. It copies the unsigned IPA to Downloads. It neither switches the system Xcode nor updates macOS. Uncommitted files are excluded. A ship-ready app still needs signing.

The classic project derives from tfourj/Palladium immediately before commit 348581aefc43ed6032578a9b2b1d90a4779f8513 under the upstream repository license. Keep target settings, packages and phases in sync with Palladium.xcodeproj/project.xcproj. Synchronized source folders include new app files automatically. The adapter checks product identities and reads APP_BUILD from the current project. Xcode 27 CI continues to use the original project.
