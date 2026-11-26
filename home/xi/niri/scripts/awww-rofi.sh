#!/usr/bin/env bash
# 壁纸选择器: rofi 网格预览 ~/.config/wallpaper/image, 选中后交给 awww 显示
set -euo pipefail

WALL_DIR="$HOME/.config/wallpaper/image"
THUMB_DIR="$HOME/.cache/wallpaper-thumbs"
STATE_FILE="$HOME/.cache/awww-wallpaper"

mkdir -p "$THUMB_DIR"

# 为新增/更新过的图片生成 256x144 缩略图
while IFS= read -r -d '' img; do
    thumb="$THUMB_DIR/${img##*/}.png"
    if [ ! -f "$thumb" ] || [ "$img" -nt "$thumb" ]; then
        # 个别图片转换失败不阻塞整个选择器
        magick "$img" -auto-orient -thumbnail '256x144^' -gravity center -extent 256x144 "$thumb" || true
    fi
done < <(find -L "$WALL_DIR" -maxdepth 1 -type f \
    \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.webp' \) -print0)

# 构建 rofi 输入: "文件名\0icon\x1f缩略图路径"
list_file=$(mktemp)
trap 'rm -f "$list_file"' EXIT
find -L "$WALL_DIR" -maxdepth 1 -type f \
    \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.webp' \) -print0 |
    while IFS= read -r -d '' img; do
        printf '%s\0icon\x1f%s\n' "${img##*/}" "$THUMB_DIR/${img##*/}.png"
    done > "$list_file"

choice=$(rofi -dmenu -i -theme wallpaper_2_line -p '壁纸' < "$list_file" || true)
[ -n "$choice" ] || exit 0

selected=$(find -L "$WALL_DIR" -maxdepth 1 -type f -name "$choice" -print -quit)
[ -n "$selected" ] || exit 1

awww img "$selected"
printf '%s\n' "$selected" > "$STATE_FILE"
