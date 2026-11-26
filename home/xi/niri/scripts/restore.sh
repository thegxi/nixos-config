#!/usr/bin/env bash
# 会话启动时恢复上次设置的壁纸(等待 awww-daemon 就绪)
set -u

state="$HOME/.cache/awww-wallpaper"
[ -f "$state" ] || exit 0

for _ in $(seq 1 20); do
    if awww img "$(cat "$state")" 2>/dev/null; then
        exit 0
    fi
    sleep 0.5
done
exit 0
