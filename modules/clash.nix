_: {
  programs.clash-verge = {
    enable = true;
    # package = pkgs-unstable.clash-verge-rev;
    autoStart = true;
    tunMode = true;
    serviceMode = true;
  };

  # 修复 clash-verge (Tauri/WebKitGTK) 偶尔白屏:
  # nouveau 驱动下 WebKitGTK 的 DMA-BUF 渲染器会偶发渲染出空白窗口
  environment.sessionVariables.WEBKIT_DISABLE_DMABUF_RENDERER = "1";
  # 若仍白屏,可再启用完全软件合成(更耗 CPU):
  # environment.sessionVariables.WEBKIT_DISABLE_COMPOSITING_MODE = "1";

  # Configure network proxy if necessary
  # 系统级代理设置
  networking.proxy = {
    default = "http://127.0.0.1:7897";
    httpProxy = "http://127.0.0.1:7897";
    httpsProxy = "http://127.0.0.1:7897";
    noProxy = "localhost,127.0.0.1,::1,*.local";
  };
}
