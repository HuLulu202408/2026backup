#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_PATH="$PROJECT_DIR/AJNetConf.xcodeproj"
SCHEME=AJNetConf
CONFIGURATION=Release
OUTPUT_DIR="$PROJECT_DIR/Build/$CONFIGURATION"
ARCHIVE_DIR="$OUTPUT_DIR/Archives"
OUTPUT_PATH="$OUTPUT_DIR/$SCHEME.xcframework"

rm -rf "$OUTPUT_PATH" "$ARCHIVE_DIR"
mkdir -p "$ARCHIVE_DIR"

echo "Archiving iPhoneOS framework..."
xcodebuild archive \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -sdk iphoneos \
  -archivePath "$ARCHIVE_DIR/$SCHEME-iphoneos.xcarchive" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO

echo "Archiving iOS Simulator framework..."
xcodebuild archive \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -sdk iphonesimulator \
  -archivePath "$ARCHIVE_DIR/$SCHEME-iphonesimulator.xcarchive" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO

echo "Creating XCFramework..."
xcodebuild -create-xcframework \
  -framework "$ARCHIVE_DIR/$SCHEME-iphoneos.xcarchive/Products/Library/Frameworks/$SCHEME.framework" \
  -framework "$ARCHIVE_DIR/$SCHEME-iphonesimulator.xcarchive/Products/Library/Frameworks/$SCHEME.framework" \
  -output "$OUTPUT_PATH"

echo "Created $OUTPUT_PATH"
