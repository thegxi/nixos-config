{pkgs, ...}: {
  home.packages = [
    pkgs.musikcube
    # MPRIS 控制: waybar 音乐模块与手动控制均依赖
    pkgs.playerctl
  ];

  # vi 风格按键(官方 wiki "vi-style navigation keys" 推荐映射):
  # 导航 h/j/k/l, 上一首/下一首 M-j/M-l, 音量 M-k/M-i
  xdg.configFile."musikcube/hotkeys.json" = {
    # 覆盖 musikcube 首次运行自动生成的默认按键文件
    force = true;
    text = builtins.toJSON {
      key_up = "k";
      key_down = "j";
      key_left = "h";
      key_right = "l";
      key_home = "KEY_HOME";
      key_end = "KEY_END";
      key_page_up = "KEY_PPAGE";
      key_page_down = "KEY_NPAGE";

      navigate_library = "a";
      navigate_library_tracks = "t";
      navigate_library_play_queue = "n";
      navigate_library_filter = "f";
      navigate_library_browse = "b";
      navigate_library_browse_artists = "1";
      navigate_library_browse_albums = "2";
      navigate_library_browse_genres = "3";
      navigate_library_album_artists = "4";
      navigate_library_playlists = "5";
      navigate_settings = "s";
      navigate_console = "`";
      navigate_jump_to_playing = "x";

      playback_toggle_pause = "^P";
      playback_stop = "^X";
      playback_previous = "M-j";
      playback_next = "M-l";
      playback_volume_down = "M-k";
      playback_volume_up = "M-i";
      playback_toggle_mute = "m";
      playback_seek_back = "u";
      playback_seek_forward = "o";
      playback_toggle_shuffle = ",";
      playback_toggle_repeat = ".";

      toggle_visualizer = "v";
      view_refresh = "KEY_F(5)";

      play_queue_hot_swap = "M-a";
      play_queue_move_up = "M-up";
      play_queue_move_down = "M-down";
      play_queue_delete = "KEY_DC";
      play_queue_playlist_save = "M-s";
      play_queue_playlist_load = "M-l";
      play_queue_playlist_rename = "M-r";
      play_queue_playlist_delete = "M-x";

      browse_playlists_new = "M-n";
      browse_playlists_rename = "M-r";
      browse_playlists_save = "M-s";
      browse_playlists_delete = "KEY_DC";
      context_menu = "M-enter";
      metadata_rescan = "^R";
    };
  };
}
