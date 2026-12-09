#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ARCHIVE_DIR="$ROOT_DIR/dist/archives"
OUTPUT_DIR="$ROOT_DIR/dist/AJMapManager.xcframework"
mkdir -p "$ARCHIVE_DIR"

for sdk in iphoneos iphonesimulator; do
  xcodebuild \
    -project "$ROOT_DIR/AJMapManager.xcodeproj" \
    -scheme AJMapManager \
    -configuration Release \
    -sdk "$sdk" \
    -derivedDataPath "$ROOT_DIR/build-$sdk" \
    SKIP_INSTALL=NO \
    BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
    CONFIGURATION_BUILD_DIR="$ARCHIVE_DIR/$sdk" \
    build
  if [[ ! -d "$ARCHIVE_DIR/$sdk/AJMapManager.framework" ]]; then
    echo "Expected static framework was not produced for $sdk" >&2
    exit 1
  fi
done

find "$OUTPUT_DIR" -type f -delete 2>/dev/null || true
find "$OUTPUT_DIR" -depth -type d -empty -delete 2>/dev/null || true
xcodebuild -create-xcframework \
  -framework "$ARCHIVE_DIR/iphoneos/AJMapManager.framework" \
  -framework "$ARCHIVE_DIR/iphonesimulator/AJMapManager.framework" \
  -output "$OUTPUT_DIR"

echo "XCFramework: $OUTPUT_DIR"
