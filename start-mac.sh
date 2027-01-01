#!/usr/bin/env bash
# 在 Mac 本机编译并启动 AI Quad Workspace。不打包 .app。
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

echo "正在编译并启动 AI Quad Workspace..."
echo "首次使用请在「系统设置 → 隐私与安全性 → 辅助功能」中授权本工具或启动它的终端。"
exec swift run --package-path "$ROOT" AIQuadWorkspace
