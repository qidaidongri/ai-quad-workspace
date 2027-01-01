#!/usr/bin/env bash
# 在 Mac 本机编译并组装可双击的 KentBuddy.app。不做云端打包。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "此脚本只能在 macOS 上运行。"
  exit 1
fi

if ! command -v swift >/dev/null 2>&1; then
  echo "未找到 Swift。请先安装 Xcode 或 Xcode Command Line Tools："
  echo "  xcode-select --install"
  exit 1
fi

if ! command -v codesign >/dev/null 2>&1; then
  echo "未找到 codesign。请先安装 Xcode Command Line Tools。"
  exit 1
fi

SCRATCH_PATH="${AI_QUAD_SCRATCH_PATH:-${HOME}/Library/Caches/kentbuddy-build}"
mkdir -p "$SCRATCH_PATH"

OUTPUT_DIR="${1:-}"
if [[ -z "$OUTPUT_DIR" ]]; then
  PARENT="$(dirname "$ROOT")"
  if [[ -d "$PARENT" && -w "$PARENT" ]]; then
    OUTPUT_DIR="$PARENT"
  else
    OUTPUT_DIR="$ROOT"
  fi
fi

if [[ "$OUTPUT_DIR" == *.app ]]; then
  APP_PATH="$OUTPUT_DIR"
else
  mkdir -p "$OUTPUT_DIR"
  APP_PATH="${OUTPUT_DIR%/}/KentBuddy.app"
fi

echo "正在以 release 模式编译 KentBuddy..."
echo "编译目录：${SCRATCH_PATH}"
swift build -c release --package-path "$ROOT" --scratch-path "$SCRATCH_PATH"

BIN_PATH=""
for candidate in \
  "${SCRATCH_PATH}/release/AIQuadWorkspace" \
  "${SCRATCH_PATH}/arm64-apple-macosx/release/AIQuadWorkspace" \
  "${SCRATCH_PATH}/x86_64-apple-macosx/release/AIQuadWorkspace"
do
  if [[ -x "$candidate" ]]; then
    BIN_PATH="$candidate"
    break
  fi
done

if [[ -z "$BIN_PATH" ]]; then
  BIN_PATH="$(find "$SCRATCH_PATH" -type f -name AIQuadWorkspace -perm -111 | head -n 1 || true)"
fi

if [[ -z "$BIN_PATH" || ! -x "$BIN_PATH" ]]; then
  echo "编译完成，但没有找到可执行文件 AIQuadWorkspace。"
  exit 1
fi

echo "正在组装 ${APP_PATH} ..."
rm -rf "$APP_PATH"
mkdir -p "${APP_PATH}/Contents/MacOS"
cp "$BIN_PATH" "${APP_PATH}/Contents/MacOS/KentBuddy"
chmod +x "${APP_PATH}/Contents/MacOS/KentBuddy"

cat > "${APP_PATH}/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key>
  <string>com.qidaidongri.KentBuddy</string>
  <key>CFBundleName</key>
  <string>KentBuddy</string>
  <key>CFBundleDisplayName</key>
  <string>KentBuddy</string>
  <key>CFBundleExecutable</key>
  <string>KentBuddy</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>CFBundleShortVersionString</key>
  <string>0.1.0</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
</dict>
</plist>
EOF

echo "正在做本地 ad-hoc 签名，便于辅助功能稳定识别 KentBuddy.app ..."
codesign --force --deep --sign - --identifier com.qidaidongri.KentBuddy "$APP_PATH"

echo ""
echo "打包完成：${APP_PATH}"
echo "请双击打开 KentBuddy.app。"
echo "首次使用请到「系统设置 → 隐私与安全性 → 系统与 App 保护覆盖」。"
echo "如果列表里没有 KentBuddy，点左下角「+」，选择 KentBuddy.app，再打开它的开关。"
echo "授权后完全退出并重新打开 KentBuddy。"
