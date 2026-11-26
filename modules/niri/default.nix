# niri 窗口管理器(系统级声明式配置)
#
# nixpkgs 26.05 与 home-manager 26.05 都移除了 programs.niri.settings,
# 这里用本地 KDL 生成器(kdl.nix)把结构化数据(settings.nix)渲染为
# /etc/niri/config.kdl, 与原先的 settings 选项等价。
#
# 验证配置: niri validate -c /etc/niri/config.kdl
# 手动渲染: nix eval --raw .#nixosConfigurations.aorus.config.environment.etc."niri/config.kdl".text
{
  lib,
  ...
}: let
  kdl = import ./kdl.nix {inherit lib;};
  settings = import ./settings.nix;
in {
  programs.niri.enable = true;

  # niri 优先读取 $XDG_CONFIG_HOME/niri/config.kdl, 其次才是这里生成的文件
  environment.etc."niri/config.kdl".text = kdl.render settings;
}
