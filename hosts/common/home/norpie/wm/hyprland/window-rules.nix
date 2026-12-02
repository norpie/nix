{...}: {
  wayland.windowManager.hyprland.settings.window_rule = [
    # Float by class
    { match.class = "dialog"; float = true; }
    { match.class = "utility"; float = true; }
    { match.class = "toolbar"; float = true; }
    { match.class = "splash"; float = true; }
    { match.class = "rustdesk"; float = true; }
    { match.class = "Rustdesk"; float = true; }

    # The Claude usage window (claude-usage-app): floating at its designed size, bottom right, just above
    # the 31 px bottom bar with the 8 px outer gap.
    {
      match.class = "^claude-usage$";
      float = true;
      size = "560 750";
      move = "monitor_w-window_w-8 monitor_h-window_h-39";
    }

    # Float by title
    { match.title = "Voice Dictation"; float = true; }

    # Workspace assignments
    { match.title = "Entertainment"; workspace = "1"; }
    { match.class = "Spotify"; workspace = "2"; }
    { match.class = "plexmediaplayer"; workspace = "4"; }
    { match.title = "qBittorrent"; workspace = "9"; }
    { match.class = "^tandem$"; workspace = "8"; }
    { match.class = "^tandem\\.exe$"; workspace = "1 silent"; }

    # XCL hides the game's own window with DWM cloaking, which Wine ignores; it shows empty and white.
    # A monitor field here moved focus there, so XCL's own window opened on that monitor too.
    { match.class = "xcl.exe"; match.title = "^A$"; workspace = "27 silent"; }
  ];

  # Hyprsplit gives each monitor 9 workspaces: DP-1 (id 0) 1-9, HDMI-A-1 (id 2) 19-27.
  wayland.windowManager.hyprland.settings.workspace_rule = [
    { workspace = "8"; monitor = "DP-1"; }
    { workspace = "27"; monitor = "HDMI-A-1"; }
  ];
}
