#!/usr/bin/env bash
#
# Builds Translator.app with the Xcode project and copies it to ./build.
#
# Usage: scripts/build.sh [--debug] [--run] [--test]
#   --debug   Build the Debug configuration (default: Release).
#   --run     Launch the app after building. A running copy quits automatically.
#   --test    Run the unit tests instead of building the app.
#
set -euo pipefail
cd "$(dirname "$0")/.."

configuration="Release"
run=false
test=false
for argument in "$@"; do
  case "$argument" in
    --debug) configuration="Debug" ;;
    --run) run=true ;;
    --test) test=true ;;
    -h|--help) sed -n '3,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $argument" >&2; exit 64 ;;
  esac
done

# Use full Xcode even when `xcode-select` points at the Command Line Tools.
if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app ]]; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

derived_data="build/DerivedData"
product="$derived_data/Build/Products/$configuration/Translator.app"

xcodebuild_common=(
  -project Translator.xcodeproj
  -scheme Translator
  -destination "platform=macOS,arch=$(uname -m)"
  -derivedDataPath "$derived_data"
  -allowProvisioningUpdates
  -quiet
)

if $test; then
  xcodebuild "${xcodebuild_common[@]}" test
  echo "Tests passed."
  exit 0
fi

xcodebuild "${xcodebuild_common[@]}" -configuration "$configuration" build

rm -rf build/Translator.app
ditto "$product" build/Translator.app

signer="$(codesign -dvv build/Translator.app 2>&1 | awk -F= '/^Authority/ && !found {print $2; found = 1}')"
echo "Built build/Translator.app ($configuration, signed by: ${signer:-ad-hoc})"

if $run; then
  open -n build/Translator.app # A new copy replaces any running one.
fi
