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

# 源码若放在云同步盘，默认 .build 容易触发 disk I/O error。
# 编译产物和数据库改放到本机缓存；可用 AI_QUAD_SCRATCH_PATH 覆盖。
SCRATCH_PATH="${AI_QUAD_SCRATCH_PATH:-${HOME}/Library/Caches/ai-quad-workspace-build}"
mkdir -p "$SCRATCH_PATH"

echo "正在编译并启动 AI Quad Workspace..."
echo "编译目录：${SCRATCH_PATH}"
echo "首次使用请在「系统设置 → 隐私与安全性 → 辅助功能」中授权本工具或启动它的终端。"
exec swift run --package-path "$ROOT" --scratch-path "$SCRATCH_PATH" AIQuadWorkspace
