{pkgs, ...}: {
  # TODO: This v
  # https://github.com/mateusauler/nixos-config/blob/9234534867e50cef659997c67a5b71eb84e28670/home-manager-modules/scripts/steam-xdg.nix
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
    settings = {
      sunshine_name = "jupiter";
      capture = "wlr";
      encoder = "software";
      # Tailscale's 100.64.0.0/10 range doesn't count as "lan" to Sunshine, so the web UI and PIN pairing
      # would be refused from the tailnet with the defaults.
      origin_web_ui_allowed = "wan";
      origin_pin_allowed = "wan";
    };
  };
  hardware.xpadneo.enable = true;
  programs = {
    gamemode.enable = true;
    steam = {
      enable = true;
      gamescopeSession.enable = true;
      package = pkgs.steam.override {
        extraProfile = ''
          export HOME=$HOME/.local/data/steam
        '';
      };
      extraPackages = with pkgs; [
        libxcursor
        libxi
        libxinerama
        libxscrnsaver
        libpng
        libpulseaudio
        libvorbis
        stdenv.cc.cc.lib
        libkrb5
        keyutils
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    # bottles
    # lutris
    glib
    protonup-ng
    protontricks
    prismlauncher
    horizon-launcher
    sgdboop
    steamcmd
    winetricks
  ];

  environment.sessionVariables = {
    STEAM_EXTRA_COMPAT_TOOLS_PATHS = "/home/norpie/.local/data/steam/.steam/root/compatibilitytools.d";
  };
}
