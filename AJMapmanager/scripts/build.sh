#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CONFIGURATION="${CONFIGURATION:-Release}"
SDK="${SDK:-iphoneos}"
OUTPUT_DIR="${OUTPUT_DIR:-$ROOT_DIR/dist/$SDK}"
xcodebuild \
  -project "$ROOT_DIR/AJMapManager.xcodeproj" \
  -target AJMapManager \
  -configuration "$CONFIGURATION" \
  -sdk "$SDK" \
  CONFIGURATION_BUILD_DIR="$OUTPUT_DIR" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  build

FRAMEWORK_DIR="$OUTPUT_DIR/AJMapManager.framework"
if [[ ! -f "$FRAMEWORK_DIR/AJMapManager" ]]; then
  echo "Expected static framework was not produced: $FRAMEWORK_DIR" >&2
  exit 1
fi

echo "Static framework: $FRAMEWORK_DIR"
echo "Static binary: $FRAMEWORK_DIR/AJMapManager"
