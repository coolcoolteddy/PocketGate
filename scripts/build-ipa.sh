#!/bin/zsh
# 在装有 Xcode 26 的 Mac 上运行，生成未签名的 PocketGate.ipa。
# 用法：在 PocketGate 文件夹执行 ./scripts/build-ipa.sh
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "缺少 XcodeGen。先执行 brew install xcodegen，再重新运行本脚本。"
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "缺少 xcodebuild。请先安装 Xcode 26。"
  exit 1
fi

xcodegen generate

rm -rf build Payload PocketGate.ipa

xcodebuild build \
  -project PocketGate.xcodeproj \
  -scheme PocketGate \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO

APP_PATH="build/Build/Products/Release-iphoneos/PocketGate.app"
if [[ ! -d "$APP_PATH" ]]; then
  echo "没有找到构建产物：$APP_PATH"
  exit 1
fi

mkdir -p Payload
cp -R "$APP_PATH" Payload/

zip -qry PocketGate.ipa Payload
rm -rf Payload

echo "已生成 PocketGate.ipa（未签名）。可用 TrollStore 或 AltStore 安装到手机。"
