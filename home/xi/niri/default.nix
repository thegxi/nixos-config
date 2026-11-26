# niri 用户侧配置
#
# WM 本身的 config.kdl 由系统级模块 modules/niri 声明式生成(/etc/niri/config.kdl),
# 这里放锁屏、空闲管理、剪切板历史和配套脚本。
{pkgs, lib, ...}: {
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
    };
  };

  # 空闲管理: 5 分钟锁屏 -> 10 分钟关屏 -> 30 分钟挂起
  # 注意: swayidle 通过 sh -c 执行命令, PATH 里只有 bash, 必须用绝对路径
  services.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = 300;
        command = "${lib.getExe pkgs.swaylock} -f";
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
      before-sleep = "${lib.getExe pkgs.swaylock} -f";
      lock = "${lib.getExe pkgs.swaylock} -f";
    };
  };

  # 剪切板历史(wl-paste --watch cliphist store)
  services.cliphist.enable = true;

  # 配套脚本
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
