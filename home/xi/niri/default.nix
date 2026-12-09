# niri 用户侧配置
#
# WM 本身的 config.kdl 由系统级模块 modules/niri 声明式生成(/etc/niri/config.kdl),
# 这里放锁屏、空闲管理、剪切板历史和配套脚本。
{pkgs, lib, config, ...}: {
  # 应用启动器 fuzzel(Mod+D)
  programs.fuzzel.enable = true;
  catppuccin.fuzzel = {
    enable = true;
    accent = "mauve";
    flavor = "mocha";
  };

  # 锁屏(Catppuccin Mocha 配色)
  programs.swaylock = {
    enable = true;
    settings = {
      color = "1e1e2e";
      font = "sans-serif";
      font-size = 24;
      inside-color = "313244";
      ring-color = "89b4fa";
      key-hl-color = "a6e3a1";
      bs-hl-color = "f38ba8";
      separator-color = "00000000";
      text-color = "cdd6f4";
      inside-clear-color = "313244";
      ring-clear-color = "f9e2af";
      inside-wrong-color = "313244";
      ring-wrong-color = "f38ba8";
      line-color = "00000000";
      line-ver-color = "00000000";
      line-wrong-color = "00000000";
      ignore-empty-password = true;
      # 空闲时也显示输入指示器(swaylock 1.8 默认隐藏, 导致锁屏看起来一片空白)
      "indicator-idle-visible" = true;
      indicator-radius = 100;
    };
  };

  # 空闲管理: 5 分钟锁屏 -> 10 分钟关屏 -> 30 分钟挂起
  # 注意: swayidle 通过 sh -c 执行命令, PATH 里只有 bash, 必须用绝对路径;
  # 且不能用 $HOME(hm 渲染成 '$HOME/...', systemd 260 起将其解析为非法
  # 变量名, 参数错位导致 swayidle 启动即崩 —— 2026-12-06 排查)。
  services.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = 300;
        command = "${config.home.homeDirectory}/.config/niri/scripts/lock.sh";
      }
      {
        timeout = 600;
        command = "${lib.getExe pkgs.niri} msg action power-off-monitors";
      }
      {
        timeout = 1800;
        command = "${pkgs.systemd}/bin/systemctl suspend";
      }
    ];
    events = {
      before-sleep = "${config.home.homeDirectory}/.config/niri/scripts/lock.sh";
      lock = "${config.home.homeDirectory}/.config/niri/scripts/lock.sh";
    };
  };

  # 剪切板历史(wl-paste --watch cliphist store)
  services.cliphist.enable = true;

  # 配套脚本
  # 锁屏脚本: 用当前壁纸生成模糊+压暗的背景再启动 swaylock。
  # 依赖通过 runtimeInputs 注入绝对路径, 在 swayidle 的受限 PATH 下也能工作。
  home.file.".config/niri/scripts/lock.sh" = {
    source = pkgs.writeShellApplication {
      name = "swaylock-lock";
      runtimeInputs = [pkgs.swaylock pkgs.imagemagick];
      text = ''
        # 读取 awww 记录的当前壁纸, 生成锁屏背景(模糊 + 压暗, 按 mtime 缓存)
        wallpaper_state="$HOME/.cache/awww-wallpaper"
        lock_bg="$HOME/.cache/swaylock-blur.png"

        if [ -r "$wallpaper_state" ]; then
          read -r img < "$wallpaper_state" || true
          if [ -n "$img" ] && [ -f "$img" ]; then
            if [ ! -f "$lock_bg" ] || [ "$img" -nt "$lock_bg" ]; then
              magick "$img" -blur 0x25 -brightness-contrast -30x0 "$lock_bg" || rm -f "$lock_bg"
            fi
            [ -f "$lock_bg" ] && exec swaylock -f -i "$lock_bg"
          fi
        fi
        exec swaylock -f
      '';
    } + "/bin/swaylock-lock";
  };
  home.file.".config/niri/scripts/capture.sh" = {
    source = ./scripts/capture.sh;
    executable = true;
  };
  home.file.".config/wallpaper/script/awww-rofi.sh" = {
    source = ./scripts/awww-rofi.sh;
    executable = true;
  };
  home.file.".config/wallpaper/script/restore.sh" = {
    source = ./scripts/restore.sh;
    executable = true;
  };
}
