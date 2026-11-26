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
  };
  programs.hyprlock.enable = true;

  # Keep tmux outside UWSM's Hyprland service cgroup so a compositor crash
  # does not terminate the tmux server and its sessions.
  users.users.norpie.linger = true;
  systemd.user.services.tmux = {
    description = "Persistent tmux server";
    wantedBy = ["graphical-session.target"];
    after = ["graphical-session.target"];
    # TPM and tmux.conf run shell scripts and commands from the usual user PATH.
    path = with pkgs; [
      bash
      tmux
      git
      fzf
      "/home/norpie/.local"
      "/etc/profiles/per-user/norpie"
      "/run/current-system/sw"
    ];
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      ExecStart = "${pkgs.tmux}/bin/tmux -D";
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
