# niri 配置数据(纯数据, 由 kdl.nix 渲染为 /etc/niri/config.kdl)
#
# 结构约定见 kdl.nix 顶部注释。快捷方式:
#   props {k=v;}  属性节点; raw "…"  正则等原始字符串
let
  props = attrs: attrs // {_props = true;};
  raw = s: {_raw = s;};

  # Catppuccin Mocha 调色板
  colors = {
    rosewater = "#f5e0dc";
    flamingo = "#f2cdcd";
    pink = "#f5c2e7";
    mauve = "#cba6f7";
    red = "#f38ba8";
    maroon = "#eba0ac";
    peach = "#fab387";
    yellow = "#f9e2af";
    green = "#a6e3a1";
    teal = "#94e2d5";
    sky = "#89dceb";
    sapphire = "#74c7ec";
    blue = "#89b4fa";
    lavender = "#b4befe";
    text = "#cdd6f4";
    subtext0 = "#a6adc8";
    surface2 = "#585b70";
    surface1 = "#45475a";
    surface0 = "#313244";
    base = "#1e1e2e";
    mantle = "#181825";
    crust = "#11111b";
  };
in {
  # 应用去掉客户端装饰(标题栏), 圆角/阴影由 niri 统一绘制
  "prefer-no-csd" = true;

  # 开机自启: 壁纸守护进程(awww)
  "spawn-at-startup" = ["awww-daemon"];
  "spawn-sh-at-startup" = [
    "wayvnc 0.0.0.0" # 远程桌面 VNC 服务
    # 恢复上次设置的壁纸(等待 awww-daemon 就绪后执行)
    "$HOME/.config/wallpaper/script/restore.sh"
  ];

  # 光标主题(与 home-manager 的 home.pointerCursor 保持一致)
  cursor = {
    "xcursor-theme" = "Adwaita";
    "xcursor-size" = 24;
    "hide-when-typing" = true;
    "hide-after-inactive-ms" = 3000;
  };

  input = {
    # 键盘: xkb 布局 / 开机数字锁 / 按键重复
    keyboard = {
      xkb = {};
      numlock = true;
      "repeat-delay" = 250;
      "repeat-rate" = 30;
    };
    # 触控板: 点按即左键 / 打字时禁用防误触(dwt)
    touchpad = {
      tap = true;
      dwt = true;
    };
  };

  outputs = {
    # 左侧主屏
    "DP-1" = {
      mode = "3840x2160@120.000";
      scale = 1.25;
      transform = "normal";
      position = props {
        x = 0;
        y = 0;
      };
    };
    # 右侧副屏
    "HDMI-A-1" = {
      mode = "1920x1080@60.000";
      scale = 1;
      transform = "normal";
      position = props {
        x = 3072;
        y = 0;
      };
    };
  };

  # 布局: 间隙 / 列宽预设 / 焦点环 / 边框 / 阴影
  layout = {
    gaps = 5;
    "center-focused-column" = "never";
    "always-center-single-column" = true;
    # Mod+R 在 1/3、1/2、2/3 屏宽之间循环
    "preset-column-widths" = {
      proportion = [0.33333 0.5 0.66667];
    };
    # Mod+Shift+R 在列内窗口高度之间循环
    "preset-window-heights" = {
      proportion = [0.33333 0.5 0.66667];
    };
    # 新窗口默认占半屏宽
    "default-column-width" = {proportion = 0.5;};
    # 焦点环: 当前窗口外圈高亮(绿色)
    "focus-ring" = {
      width = 4;
      "active-color" = colors.green;
      "inactive-color" = colors.surface1;
    };
    # 边框: 仅无 CSD 的应用显示(须配合 prefer-no-csd)
    border = {
      off = true;
      width = 4;
      "active-color" = colors.peach;
      "inactive-color" = "#505050";
      "urgent-color" = "#9b0000";
    };
    # 窗口阴影(须配合 prefer-no-csd 才可见)
    shadow = {
      on = true;
      softness = 30;
      spread = 5;
      offset = props {
        x = 0;
        y = 5;
      };
      color = "#0007";
    };
  };

  # Mod+Shift+Slash 显示快捷键列表; 启动时不自动弹出
  hotkey-overlay = {
    "skip-at-startup" = true;
  };

  # 截图保存路径(%Y-%m-%d %H-%M-%S 为 strftime 时间格式)
  "screenshot-path" = "~/screenshot/Screenshot from %Y-%m-%d %H-%M-%S.png";

  # 动画: 弹簧参数 damping-ratio 阻尼 / stiffness 刚度 / epsilon 精度
  animations = {
    # 工作区切换: 弹性滚动
    "workspace-switch" = {
      spring = props {
        damping-ratio = 1.0;
        stiffness = 1000;
        epsilon = 0.0001;
      };
    };
    # 窗口打开: 150ms 快速淡入
    "window-open" = {
      "duration-ms" = 150;
      curve = "ease-out-expo";
    };
    # 窗口关闭: 150ms 淡出
    "window-close" = {
      "duration-ms" = 150;
      curve = "ease-out-quad";
    };
    "horizontal-view-movement" = {
      spring = props {
        damping-ratio = 1.0;
        stiffness = 800;
        epsilon = 0.0001;
      };
    };
    "window-movement" = {
      spring = props {
        damping-ratio = 1.0;
        stiffness = 800;
        epsilon = 0.0001;
      };
    };
    "window-resize" = {
      spring = props {
        damping-ratio = 1.0;
        stiffness = 800;
        epsilon = 0.0001;
      };
    };
    "config-notification-open-close" = {
      spring = props {
        damping-ratio = 0.6;
        stiffness = 1000;
        epsilon = 0.001;
      };
    };
    "exit-confirmation-open-close" = {
      spring = props {
        damping-ratio = 0.6;
        stiffness = 500;
        epsilon = 0.01;
      };
    };
    "screenshot-ui-open" = {
      "duration-ms" = 200;
      curve = "ease-out-quad";
    };
    "overview-open-close" = {
      spring = props {
        damping-ratio = 1.0;
        stiffness = 800;
        epsilon = 0.0001;
      };
    };
  };

  "window-rules" = [
    # Firefox 画中画: 默认浮动小窗
    {
      matches = [
        (props {
          "app-id" = raw "firefox$";
          title = "^Picture-in-Picture$";
        })
      ];
      "open-floating" = true;
    }

    # 终端: 降低不透明度(背景若隐若现)
    {
      matches = [
        (props {"app-id" = "Alacritty";})
        (props {"app-id" = "neovide";})
      ];
      opacity = 0.92;
    }

    # 浮动终端(Mod+Shift+Return 打开): 浮动 + 60% 宽高 + 半透明
    {
      matches = [
        (props {"app-id" = "floating_terminal";})
      ];
      opacity = 0.92;
      "open-floating" = true;
      "default-column-width" = {proportion = 0.6;};
      "default-window-height" = {proportion = 0.6;};
    }

    # 输入法: 主窗口与配置工具浮动
    {
      matches = [(props {"app-id" = "fcitx5";})];
      "open-floating" = true;
    }
    {
      matches = [(props {"app-id" = "fcitx5-configtool";})];
      "open-floating" = true;
    }

    # 蓝牙管理器: 浮动
    {
      matches = [(props {"app-id" = "blueman-manager";})];
      "open-floating" = true;
    }

    # 网络连接设置 (nm-connection-editor): 浮动
    {
      matches = [(props {"app-id" = "nm-connection-editor";})];
      "open-floating" = true;
    }

    # 密码管理器: 禁止录屏/屏幕共享, 防泄密
    {
      matches = [(props {"app-id" = raw "^org\\.keepassxc\\.KeePassXC$";})];
      "block-out-from" = "screen-capture";
    }
    {
      matches = [(props {"app-id" = raw "^org\\.gnome\\.World\\.Secrets$";})];
      "block-out-from" = "screen-capture";
    }

    # 全局: 窗口圆角 12px(须配合 prefer-no-csd 绘制)
    {
      "geometry-corner-radius" = 12;
      "clip-to-geometry" = true;
    }
  ];

  binds = [
    # --- 基础 ---
    # Mod+Shift+/(即 Mod+?): 显示快捷键列表
    {
      key = "Mod+Shift+Slash";
      action = {"show-hotkey-overlay" = null;};
    }
    {
      key = "Mod+Return";
      "hotkey-overlay-title" = "打开终端: kitty";
      action = {spawn = "kitty";};
    }
    {
      key = "Mod+Shift+Return";
      "hotkey-overlay-title" = "打开终端(浮动): kitty";
      action = {spawn = ["kitty" "--class" "floating_terminal"];};
    }
    {
      key = "Mod+D";
      "hotkey-overlay-title" = "打开应用启动器: fuzzel";
      action = {spawn = "fuzzel";};
    }
    {
      key = "Mod+Shift+W";
      "hotkey-overlay-title" = "切换壁纸: rofi";
      action = {"spawn-sh" = "$HOME/.config/wallpaper/script/awww-rofi.sh";};
    }
    {
      key = "Mod+G";
      "hotkey-overlay-title" = "截图与录屏";
      action = {"spawn-sh" = "$HOME/.config/niri/scripts/capture.sh";};
    }
    {
      key = "Mod+E";
      "hotkey-overlay-title" = "文件管理器: yazi";
      action = {spawn = ["kitty" "-e" "yazi"];};
    }
    {
      key = "Mod+B";
      "hotkey-overlay-title" = "打开谷歌浏览器";
      action = {spawn = "google-chrome-stable";};
    }
    {
      key = "Mod+Shift+B";
      "hotkey-overlay-title" = "打开火狐浏览器";
      action = {spawn = "firefox";};
    }
    {
      key = "Mod+N";
      "hotkey-overlay-title" = "打开编辑器: neovim";
      action = {spawn = ["kitty" "-e" "nvim"];};
    }
    {
      key = "Mod+Alt+V";
      "hotkey-overlay-title" = "剪切板历史: cliphist";
      action = {"spawn-sh" = "cliphist-rofi-img | rofi -dmenu | cliphist-rofi-img";};
    }
    {
      key = "Super+Alt+L";
      "hotkey-overlay-title" = "锁屏: swaylock";
      action = {"spawn-sh" = "$HOME/.config/niri/scripts/lock.sh";};
    }

    # --- 音量 / 媒体(mpd) ---
    # 媒体键在锁屏状态下仍可用(allow-when-locked)
    {
      key = "XF86AudioRaiseVolume";
      "allow-when-locked" = true;
      action = {"spawn-sh" = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0";};
    }
    {
      key = "XF86AudioLowerVolume";
      "allow-when-locked" = true;
      action = {"spawn-sh" = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-";};
    }
    {
      key = "XF86AudioMute";
      "allow-when-locked" = true;
      action = {"spawn-sh" = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";};
    }
    {
      key = "XF86AudioMicMute";
      "allow-when-locked" = true;
      action = {"spawn-sh" = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";};
    }
    {
      key = "XF86AudioPlay";
      "allow-when-locked" = true;
      action = {"spawn-sh" = "mpc toggle";};
    }
    {
      key = "XF86AudioPause";
      "allow-when-locked" = true;
      action = {"spawn-sh" = "mpc pause";};
    }
    {
      key = "XF86AudioNext";
      "allow-when-locked" = true;
      action = {"spawn-sh" = "mpc next";};
    }
    {
      key = "XF86AudioPrev";
      "allow-when-locked" = true;
      action = {"spawn-sh" = "mpc prev";};
    }

    # --- 亮度 ---
    {
      key = "XF86MonBrightnessUp";
      "allow-when-locked" = true;
      action = {spawn = ["brightnessctl" "--class=backlight" "set" "+10%"];};
    }
    {
      key = "XF86MonBrightnessDown";
      "allow-when-locked" = true;
      action = {spawn = ["brightnessctl" "--class=backlight" "set" "10%-"];};
    }

    # --- 窗口管理: 焦点与移动 ---
    {
      key = "Mod+O";
      repeat = false;
      action = {"toggle-overview" = null;};
    }
    {
      key = "Mod+Q";
      repeat = false;
      action = {"close-window" = null;};
    }

    {
      key = "Mod+Left";
      action = {"focus-column-left" = null;};
    }
    {
      key = "Mod+Down";
      action = {"focus-window-down" = null;};
    }
    {
      key = "Mod+Up";
      action = {"focus-window-up" = null;};
    }
    {
      key = "Mod+Right";
      action = {"focus-column-right" = null;};
    }
    {
      key = "Mod+H";
      action = {"focus-column-left" = null;};
    }
    {
      key = "Mod+J";
      action = {"focus-window-down" = null;};
    }
    {
      key = "Mod+K";
      action = {"focus-window-up" = null;};
    }
    {
      key = "Mod+L";
      action = {"focus-column-right" = null;};
    }

    {
      key = "Mod+Ctrl+Left";
      action = {"move-column-left" = null;};
    }
    {
      key = "Mod+Ctrl+Down";
      action = {"move-window-down" = null;};
    }
    {
      key = "Mod+Ctrl+Up";
      action = {"move-window-up" = null;};
    }
    {
      key = "Mod+Ctrl+Right";
      action = {"move-column-right" = null;};
    }
    {
      key = "Mod+Ctrl+H";
      action = {"move-column-left" = null;};
    }
    {
      key = "Mod+Ctrl+J";
      action = {"move-window-down" = null;};
    }
    {
      key = "Mod+Ctrl+K";
      action = {"move-window-up" = null;};
    }
    {
      key = "Mod+Ctrl+L";
      action = {"move-column-right" = null;};
    }

    {
      key = "Mod+Home";
      action = {"focus-column-first" = null;};
    }
    {
      key = "Mod+End";
      action = {"focus-column-last" = null;};
    }
    {
      key = "Mod+Ctrl+Home";
      action = {"move-column-to-first" = null;};
    }
    {
      key = "Mod+Ctrl+End";
      action = {"move-column-to-last" = null;};
    }

    # --- 显示器间移动 ---
    {
      key = "Mod+Shift+Left";
      action = {"focus-monitor-left" = null;};
    }
    {
      key = "Mod+Shift+Down";
      action = {"focus-monitor-down" = null;};
    }
    {
      key = "Mod+Shift+Up";
      action = {"focus-monitor-up" = null;};
    }
    {
      key = "Mod+Shift+Right";
      action = {"focus-monitor-right" = null;};
    }
    {
      key = "Mod+Shift+H";
      action = {"focus-monitor-left" = null;};
    }
    {
      key = "Mod+Shift+J";
      action = {"focus-monitor-down" = null;};
    }
    {
      key = "Mod+Shift+K";
      action = {"focus-monitor-up" = null;};
    }
    {
      key = "Mod+Shift+L";
      action = {"focus-monitor-right" = null;};
    }

    {
      key = "Mod+Shift+Ctrl+Left";
      action = {"move-column-to-monitor-left" = null;};
    }
    {
      key = "Mod+Shift+Ctrl+Down";
      action = {"move-column-to-monitor-down" = null;};
    }
    {
      key = "Mod+Shift+Ctrl+Up";
      action = {"move-column-to-monitor-up" = null;};
    }
    {
      key = "Mod+Shift+Ctrl+Right";
      action = {"move-column-to-monitor-right" = null;};
    }
    {
      key = "Mod+Shift+Ctrl+H";
      action = {"move-column-to-monitor-left" = null;};
    }
    {
      key = "Mod+Shift+Ctrl+J";
      action = {"move-column-to-monitor-down" = null;};
    }
    {
      key = "Mod+Shift+Ctrl+K";
      action = {"move-column-to-monitor-up" = null;};
    }
    {
      key = "Mod+Shift+Ctrl+L";
      action = {"move-column-to-monitor-right" = null;};
    }

    # --- 工作区 ---
    {
      key = "Mod+Page_Down";
      action = {"focus-workspace-down" = null;};
    }
    {
      key = "Mod+Page_Up";
      action = {"focus-workspace-up" = null;};
    }
    {
      key = "Mod+U";
      action = {"focus-workspace-down" = null;};
    }
    {
      key = "Mod+I";
      action = {"focus-workspace-up" = null;};
    }
    {
      key = "Mod+Ctrl+Page_Down";
      action = {"move-column-to-workspace-down" = null;};
    }
    {
      key = "Mod+Ctrl+Page_Up";
      action = {"move-column-to-workspace-up" = null;};
    }
    {
      key = "Mod+Ctrl+U";
      action = {"move-column-to-workspace-down" = null;};
    }
    {
      key = "Mod+Ctrl+I";
      action = {"move-column-to-workspace-up" = null;};
    }

    {
      key = "Mod+Shift+Page_Down";
      action = {"move-workspace-down" = null;};
    }
    {
      key = "Mod+Shift+Page_Up";
      action = {"move-workspace-up" = null;};
    }
    {
      key = "Mod+Shift+U";
      action = {"move-workspace-down" = null;};
    }
    {
      key = "Mod+Shift+I";
      action = {"move-workspace-up" = null;};
    }

    # 切换回上一个工作区
    {
      key = "Mod+Tab";
      action = {"focus-workspace-previous" = null;};
    }

    # --- 鼠标滚轮 ---
    # 滚轮切换工作区/移动列; cooldown-ms 限速防止一次滚动跳过多页
    {
      key = "Mod+WheelScrollDown";
      cooldown-ms = 150;
      action = {"focus-workspace-down" = null;};
    }
    {
      key = "Mod+WheelScrollUp";
      cooldown-ms = 150;
      action = {"focus-workspace-up" = null;};
    }
    {
      key = "Mod+Ctrl+WheelScrollDown";
      cooldown-ms = 150;
      action = {"move-column-to-workspace-down" = null;};
    }
    {
      key = "Mod+Ctrl+WheelScrollUp";
      cooldown-ms = 150;
      action = {"move-column-to-workspace-up" = null;};
    }

    {
      key = "Mod+WheelScrollRight";
      action = {"focus-column-right" = null;};
    }
    {
      key = "Mod+WheelScrollLeft";
      action = {"focus-column-left" = null;};
    }
    {
      key = "Mod+Ctrl+WheelScrollRight";
      action = {"move-column-right" = null;};
    }
    {
      key = "Mod+Ctrl+WheelScrollLeft";
      action = {"move-column-left" = null;};
    }
    # Shift+滚轮: 模拟应用内的横向滚动
    {
      key = "Mod+Shift+WheelScrollDown";
      action = {"focus-column-right" = null;};
    }
    {
      key = "Mod+Shift+WheelScrollUp";
      action = {"focus-column-left" = null;};
    }
    {
      key = "Mod+Ctrl+Shift+WheelScrollDown";
      action = {"move-column-right" = null;};
    }
    {
      key = "Mod+Ctrl+Shift+WheelScrollUp";
      action = {"move-column-left" = null;};
    }

    # --- 工作区序号 ---
    # niri 是动态工作区, 按序号切换是 best effort: 序号超过当前工作区数时落到最底部(空)工作区
    {
      key = "Mod+1";
      action = {"focus-workspace" = 1;};
    }
    {
      key = "Mod+2";
      action = {"focus-workspace" = 2;};
    }
    {
      key = "Mod+3";
      action = {"focus-workspace" = 3;};
    }
    {
      key = "Mod+4";
      action = {"focus-workspace" = 4;};
    }
    {
      key = "Mod+5";
      action = {"focus-workspace" = 5;};
    }
    {
      key = "Mod+6";
      action = {"focus-workspace" = 6;};
    }
    {
      key = "Mod+7";
      action = {"focus-workspace" = 7;};
    }
    {
      key = "Mod+8";
      action = {"focus-workspace" = 8;};
    }
    {
      key = "Mod+9";
      action = {"focus-workspace" = 9;};
    }
    {
      key = "Mod+Ctrl+1";
      action = {"move-column-to-workspace" = 1;};
    }
    {
      key = "Mod+Ctrl+2";
      action = {"move-column-to-workspace" = 2;};
    }
    {
      key = "Mod+Ctrl+3";
      action = {"move-column-to-workspace" = 3;};
    }
    {
      key = "Mod+Ctrl+4";
      action = {"move-column-to-workspace" = 4;};
    }
    {
      key = "Mod+Ctrl+5";
      action = {"move-column-to-workspace" = 5;};
    }
    {
      key = "Mod+Ctrl+6";
      action = {"move-column-to-workspace" = 6;};
    }
    {
      key = "Mod+Ctrl+7";
      action = {"move-column-to-workspace" = 7;};
    }
    {
      key = "Mod+Ctrl+8";
      action = {"move-column-to-workspace" = 8;};
    }
    {
      key = "Mod+Ctrl+9";
      action = {"move-column-to-workspace" = 9;};
    }

    # --- 列合并/拆分 ---
    # 窗口单独成列时吸入相邻列; 已在列中则弹出
    {
      key = "Mod+BracketLeft";
      action = {"consume-or-expel-window-left" = null;};
    }
    {
      key = "Mod+BracketRight";
      action = {"consume-or-expel-window-right" = null;};
    }
    # 从右侧吸一个窗口到当前列底部
    {
      key = "Mod+Comma";
      action = {"consume-window-into-column" = null;};
    }
    # 把列底部窗口弹出到右侧
    {
      key = "Mod+Period";
      action = {"expel-window-from-column" = null;};
    }

    # --- 尺寸与布局 ---
    # 按预设循环列宽(1/3 → 1/2 → 2/3)
    {
      key = "Mod+R";
      action = {"switch-preset-column-width" = null;};
    }
    # 按预设循环列内窗口高度
    {
      key = "Mod+Shift+R";
      action = {"switch-preset-window-height" = null;};
    }
    {
      key = "Mod+Ctrl+R";
      action = {"reset-window-height" = null;};
    }
    {
      key = "Mod+F";
      action = {"maximize-column" = null;};
    }
    {
      key = "Mod+Shift+F";
      action = {"fullscreen-window" = null;};
    }
    # 让聚焦列占满其他列未占用的剩余空间
    {
      key = "Mod+Ctrl+F";
      action = {"expand-column-to-available-width" = null;};
    }
    {
      key = "Mod+C";
      action = {"center-column" = null;};
    }
    # 居中所有完整可见的列
    {
      key = "Mod+Ctrl+C";
      action = {"center-visible-columns" = null;};
    }
    # 列宽微调(也支持像素: "1000" / "+5"; 百分比: "25%" / "-10%")
    {
      key = "Mod+Minus";
      action = {"set-column-width" = "-10%";};
    }
    {
      key = "Mod+Equal";
      action = {"set-column-width" = "+10%";};
    }
    # 列内窗口高度微调
    {
      key = "Mod+Shift+Minus";
      action = {"set-window-height" = "-10%";};
    }
    {
      key = "Mod+Shift+Equal";
      action = {"set-window-height" = "+10%";};
    }

    # --- 浮动 ---
    # 在浮动与平铺布局之间切换窗口
    {
      key = "Mod+V";
      action = {"toggle-window-floating" = null;};
    }
    {
      key = "Mod+Shift+V";
      action = {"switch-focus-between-floating-and-tiling" = null;};
    }

    # 当前列切换为标签页显示(纵向标签而非上下堆叠)
    {
      key = "Mod+W";
      action = {"toggle-column-tabbed-display" = null;};
    }

    # --- 截图 ---
    {
      key = "Print";
      action = {screenshot = null;};
    }
    {
      key = "Ctrl+Print";
      action = {"screenshot-screen" = null;};
    }
    {
      key = "Alt+Print";
      action = {"screenshot-window" = null;};
    }
    # 区域截图到剪贴板
    {
      key = "Mod+Shift+Print";
      "hotkey-overlay-title" = "区域截图到剪贴板";
      action = {"spawn-sh" = "grim -g \"$(slurp)\" - | wl-copy";};
    }

    # --- 会话 ---
    # 远程桌面/软件 KVM 可能请求接管快捷键; 此键切换是否抑制它们。allow-inhibiting=false 保证本键始终有效
    {
      key = "Mod+Escape";
      "allow-inhibiting" = false;
      action = {"toggle-keyboard-shortcuts-inhibit" = null;};
    }
    # 退出 niri(会弹确认框, 防误触)
    {
      key = "Mod+Shift+E";
      action = {quit = null;};
    }
    {
      key = "Ctrl+Alt+Delete";
      action = {quit = null;};
    }
    # 关闭显示器; 任意输入(移动鼠标/按键)可唤醒
    {
      key = "Mod+Shift+P";
      action = {"power-off-monitors" = null;};
    }
  ];
}
