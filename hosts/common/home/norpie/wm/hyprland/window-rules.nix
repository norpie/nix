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
  ];
}
