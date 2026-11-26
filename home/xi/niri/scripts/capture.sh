#!/usr/bin/env bash
# 截图/录屏菜单: grim + slurp + satty + wf-recorder + wl-copy
set -euo pipefail

SCREENSHOT_DIR="$HOME/screenshot"
RECORD_DIR="$SCREENSHOT_DIR/record"
mkdir -p "$RECORD_DIR"

choice=$(printf '%s\n' \
    '🖼️  区域截图并编辑' \
    '🖥️  全屏截图' \
    '📋  区域截图到剪贴板' \
    '🎥  区域录屏' \
    '⏹️  停止录屏' |
    rofi -dmenu -i -theme screenshot -p '截图/录屏' || true)

case "$choice" in
    *区域截图并编辑*)
        grim -g "$(slurp)" - | satty -f -
        ;;
    *全屏截图*)
        file="$SCREENSHOT_DIR/Screenshot from $(date +'%Y-%m-%d %H-%M-%S').png"
        grim "$file"
        notify-send -i "$file" '截图' "已保存: $file"
        ;;
    *截图到剪贴板*)
        grim -g "$(slurp)" - | wl-copy
        notify-send '截图' '已复制到剪贴板'
        ;;
    *区域录屏*)
        file="$RECORD_DIR/rec-$(date +'%Y-%m-%d %H-%M-%S').mp4"
        wf-recorder -a -g "$(slurp)" -f "$file" &
        notify-send '录屏' "录制中: $file"
        ;;
    *停止录屏*)
        if pkill -x wf-recorder; then
            notify-send '录屏' '已停止'
        else
            notify-send '录屏' '没有正在进行的录屏'
        fi
        ;;
esac
