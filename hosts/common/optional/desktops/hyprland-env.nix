{
  pkgs,
  configLib,
  ...
}: {
  imports = [
    (configLib.relativeToRoot "hosts/common/optional/fonts.nix")
    # (configLib.relativeToRoot "hosts/common/optional/apps/dmenu.nix")
    # (configLib.relativeToRoot "hosts/common/optional/apps/st.nix")
  ];

  services = {
    dbus = {
      enable = true;
      implementation = "broker";
    };
    greetd = {
      enable = true;
      settings = {
        initial_session = {
          command = "${pkgs.uwsm}/bin/uwsm start hyprland.desktop";
          user = "norpie";
        };
        default_session.command = "${pkgs.greetd}/bin/agreety --cmd '${pkgs.uwsm}/bin/uwsm start hyprland.desktop'";
      };
    };
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    # start-hyprland hardcodes --safe-mode when it restarts Hyprland after a
    # crash. Restart with the normal config instead.
    package = pkgs.hyprland.overrideAttrs (old: {
      postPatch =
        (old.postPatch or "")
        + ''
          substituteInPlace start/src/main.cpp \
            --replace-fail "safeMode = true;" "safeMode = false;"
        '';
    });
  };
  programs.hyprlock.enable = true;

  # tmux runs as its own user service, outside UWSM's graphical slices, so a
  # compositor crash or logout cannot kill it. Pane processes inherit the
  # server's slice, so they survive too. Lingering keeps the user manager up
  # without any login session.
  users.users.norpie.linger = true;
  systemd.user.services.tmux = {
    description = "Persistent tmux server";
    wantedBy = ["default.target"];
    # A rebuild that touches this unit must not kill every session.
    restartIfChanged = false;
    # TPM and tmux.conf run shell scripts and commands from the usual user PATH.
    path = with pkgs; [
      bash
      tmux
      git
      fzf
      # Setuid binaries such as sudo live here; must precede the system profile.
      "/run/wrappers"
      "/home/norpie/.local"
      "/etc/profiles/per-user/norpie"
      "/run/current-system/sw"
    ];
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      # -D keeps the server in the foreground with exit-empty off. Any command
      # given with -D would need a terminal, so none is passed. If a terminal
      # already started a server on the default socket, wait for it to exit
      # instead of failing and retrying every RestartSec.
      ExecStart = pkgs.writeShellScript "tmux-server" ''
        if tmux list-sessions >/dev/null 2>&1; then
          echo "another tmux server owns the default socket; waiting for it to exit"
          while tmux list-sessions >/dev/null 2>&1; do sleep 30; done
        fi
        exec tmux -D
      '';
      # A server started with -D runs tmux.conf's `run -b` commands (TPM) only
      # once a client talks to it, and continuum only auto-restores if it loads
      # within 10s of server start. Poke it with a command that cannot start a
      # server of its own.
      ExecStartPost = pkgs.writeShellScript "tmux-server-poke" ''
        for _ in $(seq 100); do
          tmux show-options -g exit-empty >/dev/null 2>&1 && exit 0
          sleep 0.1
        done
      '';
      # tmux.conf uses $TERM when setting default-terminal.
      Environment = "TERM=alacritty";
      Restart = "always";
      RestartSec = "10s";
    };
  };

  programs.dconf.enable = true;

  # Hyprlock exits without a config; use this when a host has no user config.
  environment.etc."xdg/hypr/hyprlock.conf".text = ''
    background {
      color = rgba(30, 30, 46, 1.0)
    }

    input-field {
      size = 300, 60
      position = 0, 0
      halign = center
      valign = center
    }
  '';

  # add system packages
  environment.systemPackages = with pkgs; [
    xdg-desktop-portal
    xdg-desktop-portal-gtk
    xdg-desktop-portal-hyprland
    adwaita-icon-theme
    gsettings-desktop-schemas

    # idle
    wayland-pipewire-idle-inhibit

    # gui settings
    arandr

    # passive utilities
    libnotify
    dunst

    # temrinal
    alacritty-graphics
    chafa

    # launcher
    rofi

    # utilities
    xdotool
    wev
    slurp
    grim
    satty

    # general utilities
    playerctl

    dictation-popup

    # clipboard
    wl-clipboard
    cliphist

    # desktop utilities
    dragon-drop

    # media
    vlc

    # Photo Galleries
    shotwell
    gthumb
    image-roll
    qiv
    eog
    phototonic
    nomacs
    viewnior
    emulsion
    pqiv
    pix

    # xorg gui applications
    kdePackages.dolphin
    kdePackages.gwenview
    kdePackages.koko
    kdePackages.phonon
    kdePackages.phonon-vlc
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-rs
    # libsForQt5.phonon-backend-vlc
    # libsForQt5.phonon-backend-gstreamer

    # gstreamer
    # gst_all_1.gstreamer
    # gst_all_1.gst-libav
    # gst_all_1.gst-vaapi

    # hypr*
    hyprpaper
    hyprpolkitagent
    hyprsunset
    hyprpicker

    zathura

    # status bar
    waybar

    # cursor theme
    vanilla-dmz
  ];
}
