{...}: {
  wayland.windowManager.hyprland.settings.window_rule = [
    # Float by class
    { match.class = "dialog"; float = true; }
    { match.class = "utility"; float = true; }
    { match.class = "toolbar"; float = true; }
    { match.class = "splash"; float = true; }
    { match.class = "rustdesk"; float = true; }
    { match.class = "Rustdesk"; float = true; }

    # Float by title
    { match.title = "Voice Dictation"; float = true; }

    # Workspace assignments
    { match.title = "Entertainment"; workspace = "1"; }
    { match.class = "Spotify"; workspace = "2"; }
    { match.class = "plexmediaplayer"; workspace = "4"; }
    { match.title = "qBittorrent"; workspace = "9"; }

    # XCL hides the game's own window with DWM cloaking, which Wine ignores; it shows empty and white.
    # A monitor field here moved focus there, so XCL's own window opened on that monitor too.
    { match.class = "xcl.exe"; match.title = "^A$"; workspace = "27 silent"; }
  ];

  # 27 is HDMI-A-1's 9th workspace under hyprsplit (monitor id 2, 9 per monitor).
  wayland.windowManager.hyprland.settings.workspace_rule = [
    { workspace = "27"; monitor = "HDMI-A-1"; }
  ];
}
