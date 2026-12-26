_: {
  programs.clash-verge = {
    enable = true;
    # package = pkgs-unstable.clash-verge-rev;
    autoStart = false;
    tunMode = true;
    serviceMode = true;
  };

  # 修复 clash-verge (Tauri/WebKitGTK) 白屏/黑屏:
  # nouveau 驱动下 WebKitGTK 的 DMA-BUF 渲染器会偶发渲染出空白/黑色窗口。
  # 注意: WebKitGTK 2.52+ 中旧的 WEBKIT_DISABLE_DMABUF_RENDERER 已失效,
  # 必须改用新变量强制走共享内存渲染(仍保留视频硬解)。
  environment.sessionVariables.WEBKIT_DMABUF_RENDERER_FORCE_SHM = "1";

  # WebKitWebProcess 周期性 SIGSEGV(黑屏的另一个根源): coredump 显示
  # 崩在 JSC::linkPolymorphicCall(JIT 多态调用内联缓存链接, 与 GPU 无关)。
  # 关闭 JIT 走解释器路径即可绕开, 仪表盘类 UI 性能无感
  # (2026-12-06 排查, 参考 WebKit bug 254325)。
  environment.sessionVariables.JSC_useJIT = "0";

  # 不在这里配置静态系统代理: autoStart = false 时开机没有 clash 监听 7897,
  # 静态代理会让浏览器/终端一直指向一个不存在的代理端口 (proxy refusing connections)。
  # 需要代理时在 clash-verge 里手动打开"系统代理"开关 (它会在运行时设置/退出时还原
  # gsettings 代理), 或依赖 tunMode 透明代理。
  # Configure network proxy if necessary
  # 系统级代理设置
  #networking.proxy = {
  #  default = "http://127.0.0.1:7897";
  #  httpProxy = "http://127.0.0.1:7897";
  #  httpsProxy = "http://127.0.0.1:7897";
  #  noProxy = "localhost,127.0.0.1,::1,*.local";
  #};
}
