#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

EXPORT_METHOD="${EXPORT_METHOD:-development}"
OUTPUT_DIR="${OUTPUT_DIR:-$HOME/Desktop}"
SCHEME_CHOICE="${1:-}"
UPLOAD_CHANNEL="${2:-}"

while true; do
  if [[ -z "$SCHEME_CHOICE" ]]; then
    echo "请选择要打包的 Scheme:"
    echo "  1. 主 Scheme (haji_me_customer)"
    echo "  2. Review Scheme (haji_me_customer_review)"
    read -r -p "请输入 1 或 2: " SCHEME_CHOICE
  fi

  case "$SCHEME_CHOICE" in
    1)
      SCHEME="haji_me_customer"
      LANE="build_ipa"
      OUTPUT_PREFIX="haji_me_customer"
      SCHEME_CONFIGURATION="Debug"
      ;;
    2)
      SCHEME="haji_me_customer_review"
      LANE="build_ipa_review"
      OUTPUT_PREFIX="haji_me_customer_review"
      SCHEME_CONFIGURATION="Release"
      ;;
    *)
      echo "输入无效，请输入 1 或 2。" >&2
      SCHEME_CHOICE=""
      continue
      ;;
  esac
  break
done

while true; do
  if [[ -z "$UPLOAD_CHANNEL" ]]; then
    echo "请选择上传渠道:"
    echo "  1. 蒲公英上传"
    echo "  2. TestFlight 上传"
    echo "  3. App Store Connect 上传"
    read -r -p "请输入 1、2 或 3: " UPLOAD_CHANNEL
  fi

  case "$UPLOAD_CHANNEL" in
    1)
      UPLOAD_CHANNEL_NAME="蒲公英"
      ;;
    2)
      UPLOAD_CHANNEL_NAME="TestFlight"
      ;;
    3)
      UPLOAD_CHANNEL_NAME="App Store Connect"
      ;;
    *)
      echo "输入无效，请输入 1、2 或 3。" >&2
      UPLOAD_CHANNEL=""
      continue
      ;;
  esac
  break
done

if [[ "$UPLOAD_CHANNEL" == "2" || "$UPLOAD_CHANNEL" == "3" ]]; then
  BUILD_CONFIGURATION="Release"
else
  BUILD_CONFIGURATION="${BUILD_CONFIGURATION:-$SCHEME_CONFIGURATION}"
fi

OUTPUT_NAME="${OUTPUT_NAME:-${OUTPUT_PREFIX}_$(date +%Y%m%d_%H%M%S)}"

if ! command -v bundle >/dev/null 2>&1; then
  echo "错误: 未找到 Bundler，请先安装 Ruby 和 Bundler。" >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

if ! bundle check >/dev/null 2>&1; then
  echo "正在安装 Fastlane 依赖..."
  bundle install
fi

echo "开始打包:"
echo "  Scheme:   $SCHEME"
echo "  构建配置: $BUILD_CONFIGURATION"
echo "  上传渠道: $UPLOAD_CHANNEL_NAME"
echo "  输出目录: $OUTPUT_DIR"
if [[ "$UPLOAD_CHANNEL" == "2" ]]; then
  echo "  签名方式: App Store（TestFlight）"
  echo "  桌面输出: 不保留 IPA"
elif [[ "$UPLOAD_CHANNEL" == "3" ]]; then
  echo "  签名方式: App Store（App Store Connect）"
  echo "  文件名称: ${OUTPUT_NAME%.ipa}_app_store_connect.ipa"
else
  echo "  签名方式: Development（蒲公英）"
  echo "  桌面输出: 不保留 IPA"
fi

bundle exec fastlane ios "$LANE" \
  "scheme:$SCHEME" \
  "configuration:$BUILD_CONFIGURATION" \
  "export_method:$EXPORT_METHOD" \
  "upload_channel:$UPLOAD_CHANNEL" \
  "output_directory:$OUTPUT_DIR" \
  "output_name:$OUTPUT_NAME"
