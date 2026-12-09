#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_PATH="$PROJECT_DIR/AJNetConf.xcodeproj"
SCHEME=AJNetConf
CONFIGURATION=Release
OUTPUT_DIR="$PROJECT_DIR/Build/$CONFIGURATION"
ARCHIVE_DIR="$OUTPUT_DIR/StaticArchives"
OUTPUT_PATH="$OUTPUT_DIR/$SCHEME-static.xcframework"

rm -rf "$OUTPUT_PATH" "$ARCHIVE_DIR"
mkdir -p "$ARCHIVE_DIR"

echo "Archiving static iPhoneOS framework..."
xcodebuild archive \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -sdk iphoneos \
  -archivePath "$ARCHIVE_DIR/$SCHEME-iphoneos.xcarchive" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  MACH_O_TYPE=staticlib

echo "Archiving static iOS Simulator framework..."
xcodebuild archive \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -sdk iphonesimulator \
  -archivePath "$ARCHIVE_DIR/$SCHEME-iphonesimulator.xcarchive" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  MACH_O_TYPE=staticlib

DEVICE_FRAMEWORK="$ARCHIVE_DIR/$SCHEME-iphoneos.xcarchive/Products/Library/Frameworks/$SCHEME.framework"
SIMULATOR_FRAMEWORK="$ARCHIVE_DIR/$SCHEME-iphonesimulator.xcarchive/Products/Library/Frameworks/$SCHEME.framework"

if [[ ! -f "$DEVICE_FRAMEWORK/$SCHEME" || ! -f "$SIMULATOR_FRAMEWORK/$SCHEME" ]]; then
  echo "Static framework binary was not produced." >&2
  exit 1
fi

if file "$DEVICE_FRAMEWORK/$SCHEME" "$SIMULATOR_FRAMEWORK/$SCHEME" | grep -q "dynamically linked"; then
  echo "A dynamic framework was produced; refusing to package it as static." >&2
  exit 1
fi

echo "Creating static XCFramework..."
xcodebuild -create-xcframework \
  -framework "$DEVICE_FRAMEWORK" \
  -framework "$SIMULATOR_FRAMEWORK" \
  -output "$OUTPUT_PATH"

echo "Created $OUTPUT_PATH"
