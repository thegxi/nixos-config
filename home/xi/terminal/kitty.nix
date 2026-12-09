_: {
  programs.kitty = {
    enable = true;
    font = {
      name = "Maple Mono NF CN";
      size = 13;
    };

    settings = {
      # Gruvbox Dark 主题 (morhetz/gruvbox, kitty-themes 官方配色)
      background = "#282828";
      # 背景透明度(kitty 原生: 只透背景, 文字保持不透明)
      background_opacity = "0.85";
      foreground = "#ebdbb2";
      cursor = "#928374";
      cursor_text_color = "#282828";
      selection_background = "#3c3836";
      selection_foreground = "#928374";

      window_padding_width = 15;
      scrollback_lines = 10000;
      mouse_hide_wait = 0;
      enable_audio_bell = false;
      copy_on_select = "yes";
      cursor_shape = "beam";
      cursor_blink_interval = 0;

      color0 = "#282828";
      color1 = "#cc241d";
      color2 = "#98971a";
      color3 = "#d79921";
      color4 = "#458588";
      color5 = "#b16286";
      color6 = "#689d6a";
      color7 = "#a89984";

      color8 = "#928374";
      color9 = "#fb4934";
      color10 = "#b8bb26";
      color11 = "#fabd2f";
      color12 = "#83a598";
      color13 = "#d3869b";
      color14 = "#8ec07c";
      color15 = "#928374";
    };
  };
}
