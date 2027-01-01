#!/bin/bash
# 双击打包并打开 KentBuddy.app。失败时保留终端窗口，方便查看报错。
set -u

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT" || {
  echo "无法进入脚本所在目录：$ROOT"
  echo "启动失败。请查看上方报错。"
  echo "按回车键关闭此窗口..."
  read -r _
  exit 1
}

if [[ ! -x "./build-mac-app.sh" ]]; then
  echo "未找到可执行的 ./build-mac-app.sh。"
  echo "请确认启动脚本与 build-mac-app.sh 在同一目录，并已加上可执行权限。"
  echo "启动失败。请查看上方报错。"
  echo "按回车键关闭此窗口..."
  read -r _
  exit 1
fi

./start-mac.sh
status=$?

if [[ $status -ne 0 ]]; then
  echo ""
  echo "编译、打包或启动失败（退出码 ${status}）。请查看上方报错。"
  echo "按回车键关闭此窗口..."
  read -r _
  exit "$status"
fi

exit 0
