#!/usr/bin/env python3
"""musikcube 状态栏模块(music-status.py)

waybar custom/music 每秒轮询一次, 输出 JSON(text/tooltip/class):
- 经 MPRIS (playerctl) 读取播放状态、进度、元数据
- 标签缺失时从文件名解析歌手/歌名(曲库里 title 常是文件路径,
  artist 常是盗版站名; 文件名是「歌名 - 歌手」格式, 两种顺序都
  作为候选查歌词, 命中即止, 如 "/home/xi/Musics/033.南山南 - 马頔.mp3")
- 从 LRCLIB 拉取同步歌词, 缓存在 $XDG_CACHE_HOME/waybar-lyrics/
  (404 也会缓存, 避免每首歌反复请求)
- 按播放进度输出当前行歌词; 无歌词/前奏时显示「歌手 - 歌名」
- 纯文本歌词另存为 current.txt, 供点击模块后浮动窗口查看
"""
import bisect
import hashlib
import json
import os
import re
import shutil
import subprocess
from pathlib import Path
from urllib import error, parse, request

PLAYERCTL = os.environ.get("PLAYERCTL") or shutil.which("playerctl") or "playerctl"
CACHE_DIR = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "waybar-lyrics"
UA = "waybar-music/0.1 (github.com/xi/nixos-dotfiles)"
SEP = "\x1f"  # 字段分隔符, 文件名里不会出现

TIME_TAG = re.compile(r"\[(\d{1,3}):(\d{1,2}(?:\.\d+)?)\]")
TRACK_NO = re.compile(r"^\s*\d{1,3}\s*[.\-、]\s*")  # 文件名开头的音轨号 "006."
EXT_RE = re.compile(r"\.[A-Za-z0-9]{1,5}$")
META_TAG = re.compile(r"^\s*\[[^\]\d][^\]]*\]\s*$")  # [ar:..] [ti:..] 等标签行

# 状态图标 (MDI): 󰐊 f040a 播放, 󰏤 f03e4 暂停
GLYPHS = {"Playing": "\U000F040A", "Paused": "\U000F03E4", "Stopped": "⏹"}


def run(*args):
    try:
        p = subprocess.run([PLAYERCTL, *args], capture_output=True, text=True, timeout=3)
        return p.stdout.strip() if p.returncode == 0 else None
    except Exception:
        return None


def player_name():
    """playerctl -l 里 musiackube 的名字带 instance 后缀
    (如 musikcube.instance5129), 动态发现以兼容重启后变化。"""
    out = run("-l")
    if not out:
        return None
    for line in out.splitlines():
        if line.startswith("musikcube"):
            return line
    return None


def get_state():
    name = player_name()
    if not name:
        return None
    fmt = "{{artist}}%s{{title}}%s{{mpris:length}}%s{{album}}" % (SEP, SEP, SEP)
    meta = run("-p", name, "metadata", "-f", fmt)
    status = run("-p", name, "status")
    if meta is None or status is None:
        return None
    artist, title, length, album = (meta.split(SEP) + ["", "", "", ""])[:4]
    try:
        length_s = int(int(length) / 1e6) if length else None
    except ValueError:
        length_s = None
    pos = run("-p", name, "position")  # playerctl 输出秒 (浮点)
    try:
        pos_s = float(pos) if pos else None
    except ValueError:
        pos_s = None
    return {
        "name": name,
        "status": status,
        "artist": artist.strip(),
        "title": title.strip(),
        "album": album.strip(),
        "length": length_s,
        "pos": pos_s,
    }


def parse_candidates(artist, title):
    """生成 (歌手, 歌名) 候选列表, 按可能性排序。

    title 是文件路径说明标签缺失, 从文件名解析; 曲库命名是
    「歌名 - 歌手」(033.南山南 - 马頔.mp3), 但也兼容「歌手 - 歌名」,
    两种顺序都查, 命中的组合缓存在磁盘上。"""

    def dedupe(pairs):
        seen, out = set(), []
        for a, t in pairs:
            if t and (a, t) not in seen:
                seen.add((a, t))
                out.append((a, t))
        return out

    if "/" in title or title.lower().endswith((".mp3", ".flac", ".wav", ".ogg", ".m4a", ".opus", ".aac")):
        base = TRACK_NO.sub("", EXT_RE.sub("", os.path.basename(title))).strip()
        if " - " in base:
            left, right = base.split(" - ", 1)
            # 先按曲库惯例「歌名 - 歌手」即 (right, left), 再试相反顺序
            return dedupe([(right.strip(), left.strip()), (left.strip(), right.strip())])
        return dedupe([("", base)])
    return dedupe([(artist, title)])


def fetch_lrc(candidates, duration):
    """按候选顺序查 LRCLIB, 返回第一份命中的歌词; 全部未命中返回 None。"""
    for artist, title in candidates:
        text = fetch_lrc_pair(artist, title, duration)
        if text:
            return text
    return None


def fetch_lrc_pair(artist, title, duration):
    """LRCLIB 查一首歌, 磁盘缓存; 先带 duration 查询提高同名歌命中率,
    404 则去掉 duration 重试; 网络失败不缓存。"""
    CACHE_DIR.mkdir(parents=True, exist_ok=True)

    def key(d):
        return hashlib.sha1(f"{artist}{SEP}{title}{SEP}{d or ''}".encode()).hexdigest()

    attempts = [duration] if duration and 10 <= duration <= 3600 else []
    attempts.append("")

    for d in attempts:
        lrc_file = CACHE_DIR / f"{key(d)}.lrc"
        miss_file = CACHE_DIR / f"{key(d)}.404"
        if lrc_file.exists():
            return lrc_file.read_text(encoding="utf-8", errors="replace")
        if miss_file.exists():
            continue
        url = "https://lrclib.net/api/get?" + parse.urlencode(
            {"artist_name": artist, "track_name": title, **({"duration": d} if d else {})}
        )
        req = request.Request(url, headers={"User-Agent": UA, "Lrclib-Client": "waybar-music v0.1"})
        try:
            with request.urlopen(req, timeout=8) as r:
                data = json.load(r)
        except error.HTTPError as e:
            if e.code == 404:
                miss_file.write_text("")
                continue
            return None
        except Exception:
            return None
        text = (data.get("syncedLyrics") or data.get("plainLyrics") or "").strip()
        if text:
            lrc_file.write_text(text)
            return text
        miss_file.write_text("")
    return None


def parse_lrc(text):
    """[mm:ss.xx] 时间标签 → (秒, 文本) 列表; 纯文本歌词返回空列表。"""
    items = []
    for raw in text.splitlines():
        times = [int(m) * 60 + float(s) for m, s in TIME_TAG.findall(raw)]
        if not times:
            continue
        content = TIME_TAG.sub("", raw).strip()
        if not content:
            continue
        for t in times:
            items.append((t, content))
    items.sort()
    return items


def current_line(items, pos):
    """进度对应的歌词行; 前奏(进度早于第一行)返回空。"""
    if not items:
        return ""
    if pos is None:
        return items[0][1]
    i = bisect.bisect_right([t for t, _ in items], pos) - 1
    return items[i][1] if i >= 0 else ""


def strip_meta(text):
    """去掉 [ar:..] [ti:..] 等标签行与纯时间戳空行, 供 tooltip 与浮动窗口显示。"""
    keep = []
    for l in text.splitlines():
        if META_TAG.match(l):
            continue
        if TIME_TAG.search(l) and not TIME_TAG.sub("", l).strip():
            continue
        keep.append(l)
    return "\n".join(keep).strip()


def main():
    st = get_state()
    if not st or not st["title"]:
        print(json.dumps({"text": "", "class": "hidden"}))
        return

    candidates = parse_candidates(st["artist"], st["title"])
    artist, title = candidates[0]  # 显示用: 最可能的组合
    lrc = fetch_lrc(candidates, st["length"])
    line = current_line(parse_lrc(lrc) if lrc else [], st["pos"])

    cls = {"Playing": "playing", "Paused": "paused"}.get(st["status"], "stopped")
    icon = GLYPHS.get(st["status"], "♪")  # ♪
    body = line or f"{artist} - {title}"
    out = {"text": f"{icon} {body}", "tooltip": "", "class": cls}

    if lrc:
        plain = strip_meta(lrc)
        tip = "\n".join(x for x in (f"{artist} - {title}", st["album"], "", plain) if x)
        lines = tip.splitlines()
        if len(lines) > 80:
            tip = "\n".join(lines[:80] + ["…"])
        out["tooltip"] = tip
        # 供点击后浮动窗口查看的纯文本(每次覆盖, 保证是最新一首)
        try:
            (CACHE_DIR / "current.txt").write_text(f"{artist} - {title}\n\n{plain}\n")
        except OSError:
            pass

    print(json.dumps(out, ensure_ascii=False))


if __name__ == "__main__":
    main()
