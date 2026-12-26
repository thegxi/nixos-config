{
  lib,
  pkgs,
  pkgs-unstable,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ./modules
  ];

  nix.settings.trusted-users = ["root" "xi"];
  nixpkgs.config.allowUnfree = true;
  # 26.05 的 cloud-hypervisor 53.1 被标记为不安全 (CVE-2026-149223),
  # 而 libvirtd 的 virtchd 服务无条件依赖它; 用 unstable 的 55.0 (已修复) 替代
  nixpkgs.overlays = [
    (final: prev: {
      cloud-hypervisor = pkgs-unstable.cloud-hypervisor;
    })
  ];
  nix.settings.experimental-features = ["nix-command" "flakes"];

  environment.systemPackages = with pkgs; [
    google-chrome
    pulseaudio
    pciutils # lspci
    ffmpeg
    libva
    libva-utils
    power-profiles-daemon
    neovim
    git
    curl
    wget
    bluez
    cachix
    # vpn client
    openconnect
  ];
  programs.steam.enable = true;
  programs.steam.fontPackages = with pkgs; [source-han-sans];
  programs.zsh.enable = true;

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    TERMINAL = "kitty";
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "fcitx";
    QT5_IM_MODULE = "fcitx";
  };

  # NOTE: 敏感环境变量加载 (ai_api_key等)
  age.identityPaths = [
    "/home/xi/.ssh/id_ed25519"
  ];
  # age.secrets."ai_api_key" = {
  #   file = ./secrets/ai_api_key.age;
  #   owner = "xi";
  # };

  users.users.xi = {
    description = "Xi";
    isNormalUser = true;
    home = "/home/xi";
    shell = pkgs.zsh;
    ignoreShellProgramCheck = true;
    hashedPassword = "$y$j9T$2OIYhxfmYnmwdY0bMZDZl1$WMoaTny36wEf0vTafsRCpWBZ.mn7iV7Myr/Q02qSFM7";
    extraGroups = ["wheel" "networkmanager" "audio" "input" "video" "docker" "kvm" "libvirtd"];
  };
  security.sudo.wheelNeedsPassword = false; # sudo组是否需要密码

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # Low-power CPUs use the kernel parameters below to avoid crashes
  boot.kernelParams = ["ahci.mobile_lpm_policy=1"];

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  services.openssh.settings.PermitRootLogin = "yes";
  services.timesyncd.enable = true;

  # 玲珑商店
  # services.linyaps.enable = true;

  # U盘自动加载
  services.udisks2.enable = true;

  # networking
  networking.hostName = "aorus";
  networking.networkmanager.enable = true;
  # 固定公共 DNS: 路由器 (192.168.31.1) 的 IPv4 DNS 无响应, 而 clash TUN 的
  # dns-hijack 对发往局域网网关的查询也不应答, 导致每次解析都要等 5s×2 超时
  # 才回落到 IPv6 链路本地 DNS, 总耗时 ~10s (plenary/leetcode.nvim 10s 超时即由此触发)。
  # 223.5.5.5/119.29.29.29 直连 <1ms, 且无论 clash TUN 是否运行都可用。
  networking.nameservers = [ "223.5.5.5" "119.29.29.29" ];
  # openresolv 把 networking.nameservers 注册为 metric=1 的 "static" 接口, 排序在
  # NetworkManager (metric 0) 之后。把 static 加入 interface_order 使其排在最前。
  networking.resolvconf.extraConfig = "interface_order='lo lo[0-9]* static'";
  networking.firewall.allowedTCPPorts = [
    5900
  ];

  # 禁用所有形式的睡眠和休眠
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "yes"; # 如果只想禁用休眠，可以保持 Suspend 启用
    AllowHibernation = "no"; # 禁用休眠 (Hibernate)
    AllowHybridSleep = "no"; # 禁用混合睡眠 (Hybrid Sleep)
    AllowSuspendThenHibernate = "no"; # 禁用先睡眠后休眠
  };

  # timezone and local
  time.timeZone = "Asia/Shanghai";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_TIME = "zh_CN.UTF-8";
    LC_MEASUREMENT = "zh_CN.UTF-8";
    LC_NUMERIC = "zh_CN.UTF-8";
    LC_PAPER = "zh_CN.UTF-8";
    LC_CTYPE = "zh_CN.UTF-8";
  };

  console = {
    font = "Lat2-Terminus16";
    keyMap = lib.mkDefault "us";
    useXkbConfig = true; # use xkb.options in tty.
  };

  fonts.packages = with pkgs; [
    maple-mono.NF-CN
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji

    bakoma_ttf
    cm_unicode
    newcomputermodern

    dejavu_fonts

    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    nerd-fonts.comic-shanns-mono
  ];

  fonts = {
    enableDefaultPackages = true;
    fontconfig = {
      enable = true;
      antialias = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel = {
        rgba = "rgb";
        lcdfilter = "default";
      };
      defaultFonts = {
        monospace = ["Maple Mono NF CN"];
        serif = ["Noto Serif" "Noto Sans CJK SC"];
        sansSerif = ["Noto Sans" "Noto Serif CJK SC"];
      };
    };
  };

  # 窗口管理器
  programs.xwayland.enable = true;
  # Niri(配置见 modules/niri)
  services.displayManager.gdm.enable = true;
  services.gnome.gnome-keyring.enable = true;
  services.xserver.enable = true;
  security.pam.services.gdm.enableGnomeKeyring = true;

  # Enable sound.
  services.pulseaudio.enable = false;
  # OR
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.extraConfig."51-bluez-sbc" = {
      # SBC-XQ (双倍码率的非标准扩展) 在信号弱时反而加剧卡顿,
      # 回落标准 SBC (2026-12-06 蓝牙杂音排查)。
      "monitor.bluez.properties" = {
        "bluez5.enable-sbc-xq" = false;
      };
    };
  };

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Realtek RTL8852CU 蓝牙适配器: 禁止 USB 自动挂起。
  # 恢复时 SCO 包丢失/错乱会导致声音卡顿断续 (2026-12-06 排查)。
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="0852", ATTR{power/control}="on"
  '';

  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  hardware = {
    enableAllFirmware = true; # 自动安装所有固件
    cpu.intel.updateMicrocode = true; # Intel CPU
    # cpu.amd.updateMicrocode = true; # AMD CPU
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
      intel-vaapi-driver
    ];
  };

  nix.gc = {
    automatic = lib.mkDefault true;
    dates = lib.mkDefault "weekly";
    options = lib.mkDefault "--delete-older-than 7d";
  };

  system.stateVersion = "26.05";
}
