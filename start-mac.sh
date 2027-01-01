#!/usr/bin/env bash
# 在 Mac 本机打包并打开 KentBuddy.app。
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "此脚本只能在 macOS 上运行。"
  exit 1
fi

"$ROOT/build-mac-app.sh" "$ROOT"
APP_PATH="$ROOT/KentBuddy.app"

if [[ ! -d "$APP_PATH" ]]; then
  echo "没有生成 KentBuddy.app。"
  exit 1
fi

echo "正在打开 KentBuddy.app ..."
open "$APP_PATH"
