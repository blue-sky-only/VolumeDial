#!/bin/bash
set -euo pipefail

AGENT_LABEL="com.volumedial.app"
AGENT_PLIST="$HOME/Library/LaunchAgents/${AGENT_LABEL}.plist"

echo "卸载 VolumeDial 开机自启动..."

# 停止当前由 LaunchAgent 管理的应用
launchctl bootout "gui/$(id -u)" "$AGENT_PLIST" 2>/dev/null || true
pkill -f "$HOME/Applications/VolumeDial.app/Contents/MacOS/VolumeDial" 2>/dev/null || true

rm -f "$AGENT_PLIST"

echo "已关闭开机自启动。"
echo "应用文件仍保留在 $HOME/Applications/VolumeDial.app，如需彻底删除可手动移除。"
