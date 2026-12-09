# waybar 状态栏(niri 合成器)
#
# - 主题: Gruvbox Dark 调色板内联定义(变量名沿用 Catppuccin 的角色命名,
#   值已换成 Gruvbox, 与 kitty 的 Gruvbox 主题一致)。
# - 启动: systemd 用户服务, 随 GDM + niri 的 graphical-session.target
#   自动启动(与 swayidle / cliphist 相同)。
# - 动作: 点击/滚轮命令全部写绝对路径, 不受服务 PATH 影响。
{
  pkgs,
  lib,
  ...
}: let
  inherit (lib) getExe getExe' concatStringsSep mapAttrsToList;

  # Gruvbox Dark 调色板(变量名沿用 Catppuccin 角色命名, 值已换成 Gruvbox)
  colors = {
    rosewater = "#fbf1c7";
    flamingo = "#d65d0e";
    pink = "#b16286";
    mauve = "#d3869b";
    red = "#fb4934";
    maroon = "#cc241d";
    peach = "#fe8019";
    yellow = "#fabd2f";
    green = "#b8bb26";
    teal = "#8ec07c";
    sky = "#83a598";
    sapphire = "#458588";
    blue = "#83a598";
    lavender = "#d5c4a1";
    text = "#ebdbb2";
    subtext1 = "#bdae93";
    subtext0 = "#a89984";
    overlay2 = "#7c6f64";
    overlay1 = "#665c54";
    overlay0 = "#504945";
    surface2 = "#928374";
    surface1 = "#504945";
    surface0 = "#3c3836";
    base = "#282828";
    mantle = "#1d2021";
    crust = "#141617";
  };

  # 渲染为 CSS 颜色变量, 供下方 style 使用
  palette = concatStringsSep "\n"
    (mapAttrsToList (name: color: "@define-color ${name} ${color};") colors);

  wpctl = getExe' pkgs.wireplumber "wpctl";
  brightnessctl = getExe pkgs.brightnessctl;
  swayncClient = getExe' pkgs.swaynotificationcenter "swaync-client";
  # 点击监控模块: 以浮动窗口打开 btop(复用 niri 的 floating_terminal 窗口规则)
  btopFloat = "${getExe pkgs.kitty} --class floating_terminal -e btop";
  # 自定义网络模块: nmcli 输出 网卡+连接名称 (waybar 内置 network 模块
  # 没有"连接名称"占位符, 有线连接的 profile 名拿不到, 故用脚本)
  networkScript = pkgs.writeShellApplication {
    name = "waybar-network";
    runtimeInputs = [pkgs.networkmanager pkgs.jq];
    text = ''
      set -euo pipefail

      # 第一个活动连接: NAME:DEVICE:TYPE
      line="$(nmcli -t -f NAME,DEVICE,TYPE connection show --active | head -1)"
      if [ -z "$line" ]; then
        exec jq -nc --arg t "$(printf '\U000F0572') Offline" \
          --arg tip "无活动连接"$'\n'"左键: 选择网络 | 右键: 连接设置" \
          '{text:$t, tooltip:$tip, class:"disconnected"}'
      fi
      IFS=: read -r name dev type <<< "$line"

      if [ "$type" = "802-11-wireless" ]; then
        # WiFi: 按信号强度选图标 (MDI wifi-strength-1..4)
        sig="$(nmcli -t -f IN-USE,SIGNAL device wifi list --rescan no | awk -F: '$1=="*"{print $2; exit}')"
        [ -z "$sig" ] && sig=0
        if   [ "$sig" -ge 75 ]; then ic=$'\U000F0922'
        elif [ "$sig" -ge 50 ]; then ic=$'\U000F0921'
        elif [ "$sig" -ge 25 ]; then ic=$'\U000F0920'
        else ic=$'\U000F091F'; fi
        tip="$name ($dev) · 信号 $sig%"
      else
        ic=$'\U000F0201'
        tip="$name ($dev)"
      fi
      ip="$(nmcli -g IP4.ADDRESS device show "$dev" | head -1)"
      exec jq -nc --arg t "$ic $dev · $name" \
        --arg tip "$tip · $ip"$'\n'"左键: 选择网络 | 右键: 连接设置" \
        '{text:$t, tooltip:$tip, class:"connected"}'
    '';
  };
  # 点击网络模块: 浮动窗口打开 nmtui-connect, 直接进连接选择界面
  nmtuiConnect = "${getExe pkgs.kitty} --class floating_terminal -e ${getExe' pkgs.networkmanager "nmtui-connect"}";
  # 右键网络模块: 连接设置(新建/编辑连接)
  # nm-connection-editor 在 nixpkgs 的包名是 networkmanagerapplet
  nmConnEdit = getExe' pkgs.networkmanagerapplet "nm-connection-editor";
  playerctl = getExe pkgs.playerctl;
  # 音乐模块: 经 MPRIS 读 musikcube 状态, 显示歌曲 + 当前行歌词(LRCLIB),
  # 输出 JSON 见 music-status.py 顶部注释
  musicStatus = pkgs.writeShellApplication {
    name = "waybar-music-status";
    runtimeInputs = [pkgs.playerctl pkgs.python3];
    text = "exec ${getExe pkgs.python3} ${./music-status.py}";
  };
  # 右键音乐模块: 浮动窗口查看完整歌词(复用 niri 的 floating_terminal 规则)
  musicLyrics = pkgs.writeShellApplication {
    name = "waybar-music-lyrics";
    runtimeInputs = [pkgs.less pkgs.kitty];
    text = ''
      f="''${XDG_CACHE_HOME:-''$HOME/.cache}/waybar-lyrics/current.txt"
      [ -f "$f" ] || exit 0
      exec ${getExe pkgs.kitty} --class floating_terminal \
        -e ${getExe' pkgs.less "less"} -R "$f"
    '';
  };
in {
  programs.waybar = {
    enable = true;
    systemd.enable = true; # 此模块默认关闭, 必须显式开启

    settings = [
      {
        layer = "top";
        position = "top";
        height = 36;
        spacing = 0; # 间距交给 CSS 控制
        reload_style_on_change = true; # style.css 变化时自动重载

        modules-left = ["niri/workspaces"];
        modules-center = ["niri/window"];
        modules-right = ["custom/network" "pulseaudio" "backlight" "battery" "cpu" "memory" "temperature" "custom/music" "clock" "tray"];

        # niri 动态工作区: 数字圆圈图标(MDI 字形, Maple Mono NF 覆盖), 点击即切换
        "niri/workspaces" = {
          format = "{icon}";
          format-icons = {
            "1" = "󰲡"; # f0ca1
            "2" = "󰲣"; # f0ca3
            "3" = "󰲥"; # f0ca5
            "4" = "󰲧"; # f0ca7
            "5" = "󰲩"; # f0ca9
            "6" = "󰲫"; # f0cab
            "7" = "󰲭"; # f0cad
            "8" = "󰲯"; # f0caf
            "9" = "󰲱"; # ff0cb1
            "default" = ""; # f111
          };
        };

        # 当前窗口标题(各显示器独立显示)
        "niri/window" = {
          format = "{title}";
          max-length = 60;
          separate-outputs = true;
        };

        "custom/network" = {
          exec = getExe networkScript;
          interval = 5;
          return-type = "json";
          format = "{}";
          on-click = nmtuiConnect;
          on-click-right = nmConnEdit;
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "󰖜"; # md-volume-mute
          format-icons = {
            default = ["󰕾" "󰕽"]; # md-volume-low / md-volume-high
          };
          on-click = "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle";
          on-scroll-up = "${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%+ -l 1.0";
          on-scroll-down = "${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        };

        backlight = {
          format = "󰳑 {percent}%"; # md-brightness-6
          on-scroll-up = "${brightnessctl} --class=backlight set +5%";
          on-scroll-down = "${brightnessctl} --class=backlight set 5%-";
        };

        battery = {
          format = "{capacity}% {icon}";
          states = {
            warning = 30;
            critical = 15;
          };
          tooltip-format = "{timeTo}";
        };

        cpu = {
          format = " {usage}%"; # fa-microchip
          interval = 2;
          states = {
            warning = 70;
            critical = 90;
          };
          tooltip-format = "load {load1} / {load5} / {load15}";
          on-click = btopFloat;
        };

        memory = {
          format = "󰍛 {percentage}%"; # md-memory
          interval = 5;
          states = {
            warning = 70;
            critical = 90;
          };
          tooltip-format = "{used} / {total}  (swap {swapUsed})";
          on-click = btopFloat;
        };

        # CPU 封装温度(x86_pkg_temp, thermal_zone0 编号稳定)
        temperature = {
          format = "󰔥 {temperatureC}°C"; # md-thermometer
          thermal-zone = 0;
          interval = 5;
          states = {
            warning = 75;
            critical = 90;
          };
        };

        # musikcube: 显示歌曲 + 当前行歌词, 左键播放/暂停, 中键停止,
        # 右键浮动窗口看完整歌词, 滚轮上一首/下一首
        "custom/music" = {
          exec = getExe musicStatus;
          interval = 1;
          return-type = "json";
          format = "{}";
          hide-empty-text = true; # musikcube 未运行时整个模块隐藏
          max-length = 60;
          on-click = "${playerctl} -p musikcube play-pause";
          on-click-middle = "${playerctl} -p musikcube stop";
          on-click-right = getExe musicLyrics;
          on-scroll-up = "${playerctl} -p musikcube previous";
          on-scroll-down = "${playerctl} -p musikcube next";
        };

        clock = {
          format = "{:%H:%M}";
          format-alt = "{:%m-%d %a}"; # 左键点击在两者间切换
          tooltip-format = "{:%Y-%m-%d %A}";
          on-click-right = "${swayncClient} -t"; # 右键打开/关闭通知中心
        };

        tray = {
          icon-size = 18;
          spacing = 8;
          show-passive-items = true; # 也显示后台托盘图标
        };
      }
    ];

    style = ''
      ${palette}
      @define-color accent @mauve;

      /* ================= 全局 ================= */
      * {
        font-family: "Maple Mono NF CN", "Noto Sans CJK SC", sans-serif;
        font-size: 13px;
        border: none;
        border-radius: 0;
        min-height: 0;
        box-shadow: none;
        text-shadow: none;
      }

      /* 全宽贴顶条 */
      window#waybar {
        background: alpha(@base, 0.9);
        color: @text;
        border-radius: 0;
        margin: 0;
      }

      /* ================= 工作区 ================= */
      #workspaces {
        margin: 0 4px;
      }
      #workspaces button {
        padding: 0 8px;
        margin: 3px 2px;
        color: @subtext0;
        background: transparent;
        border-radius: 8px;
        transition: all 0.15s ease;
      }
      #workspaces button:hover {
        background: @surface0;
        color: @text;
      }
      #workspaces button.active {
        background: @accent;
        color: @base;
        font-weight: bold;
      }
      #workspaces button.urgent {
        background: @red;
        color: @base;
      }

      /* ================= 窗口标题 ================= */
      #window {
        color: @subtext0;
        padding: 0 12px;
      }
      /* 当前显示器无窗口时不占位 */
      #window.empty {
        padding: 0;
        margin: 0;
      }

      /* ================= 右侧模块 ================= */
      #custom-network, #pulseaudio, #backlight, #battery, #cpu, #memory, #temperature, #custom-music, #clock {
        padding: 0 12px;
        margin: 3px 2px;
        border-radius: 8px;
      }
      #tray {
        padding: 0 8px;
      }

      #custom-network { color: @sapphire; }
      #custom-network.disconnected { color: @red; }

      #pulseaudio { color: @peach; }
      #pulseaudio.muted { color: @surface2; }

      #backlight { color: @yellow; }

      #battery { color: @green; }
      #battery.warning { color: @peach; }
      #battery.critical { color: @red; }

      #cpu { color: @blue; }
      #memory { color: @teal; }
      #temperature { color: @flamingo; }
      #cpu.warning, #memory.warning, #temperature.warning { color: @peach; }
      #cpu.critical, #memory.critical, #temperature.critical { color: @red; }

      #clock {
        color: @mauve;
        font-weight: bold;
      }

      /* ================= 音乐模块 ================= */
      #custom-music { color: @lavender; }
      #custom-music.paused { color: @subtext0; }
      #custom-music.stopped { color: @overlay1; }

      /* ================= 提示气泡 ================= */
      tooltip {
        background: @mantle;
        border: 1px solid @surface1;
        border-radius: 8px;
      }
      tooltip label {
        color: @text;
        padding: 4px 8px;
      }
    '';
  };
}
