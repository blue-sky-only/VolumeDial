#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

APP_SOURCE="$PWD/VolumeDial.app"
APP_TARGET="$HOME/Applications/VolumeDial.app"
AGENT_LABEL="com.volumedial.app"
AGENT_PLIST="$HOME/Library/LaunchAgents/${AGENT_LABEL}.plist"

if [ ! -d "$APP_SOURCE" ]; then
    echo "未找到 $APP_SOURCE，请先执行 ./Scripts/build_app.sh 构建应用。"
    exit 1
fi

echo "安装 VolumeDial 开机自启动..."

# 退出当前正在运行的应用，避免启动时出现两个菜单栏图标
pkill -f "$APP_TARGET/Contents/MacOS/VolumeDial" 2>/dev/null || true
pkill -f "$APP_SOURCE/Contents/MacOS/VolumeDial" 2>/dev/null || true

# 复制应用到用户级应用程序目录，无需管理员权限
mkdir -p "$HOME/Applications"
rm -rf "$APP_TARGET"
cp -R "$APP_SOURCE" "$APP_TARGET"
echo "应用已安装到：$APP_TARGET"

# 写入 LaunchAgent 配置
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$AGENT_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>${AGENT_LABEL}</string>
    <key>ProgramArguments</key>
    <array>
        <string>${APP_TARGET}/Contents/MacOS/VolumeDial</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <false/>
</dict>
</plist>
PLIST

# 重新加载配置（若已存在则先卸载）
launchctl bootout "gui/$(id -u)" "$AGENT_PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$AGENT_PLIST"

echo "开机自启动已安装完成。"
echo "应用已随本次安装启动；下次登录时也会自动启动。"
