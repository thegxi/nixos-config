{pkgs, pkgs-unstable, ...}: {
  home.packages = with pkgs; [
    typst

    nodejs_24

    # rustup
    rustc
    cargo
    rustfmt

    go

    python314
    uv

    gcc15
    gdb
    pkg-config
    cmake
    gnumake
    ninja
  ] ++ [
    # 使用 unstable 版 pnpm，26.05 的 pnpm 10.34.0 因 CVE 被标记为不安全
    pkgs-unstable.pnpm_10
  ];
}
