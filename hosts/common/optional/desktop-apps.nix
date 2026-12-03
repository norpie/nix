{
  pkgs,
  lib,
  configLib,
  ...
}: let
  # vscode-insiders = (pkgs.vscode.override
  #   {
  #     isInsiders = true;
  #   })
  #   .overrideAttrs (oldAttrs: rec {
  #   src = builtins.fetchTarball {
  #     url = "https://code.visualstudio.com/sha/download?build=insider&os=linux-x64";
  #     # sha256 = lib.fakeHash;
  #     name = "vsode-insiders-linux-x64-12l49a9wj6g8jffy7gp6qmbias0cqfn94jafkjdwg753gd878c0b";
  #     sha256 = "1v22r5rj48jigd7riylrx0s6dbqg84vjl9gl5fvqasvadafy5vx9";
  #   };
  #   version = "latest";
  #
  #   buildInputs = oldAttrs.buildInputs ++ [pkgs.krb5];
  # });
in {
  imports = [
    (configLib.relativeToRoot "hosts/common/optional/apps/spotify.nix")
  ];

  environment.systemPackages = with pkgs; [
    mpv

    librewolf
    google-chrome

    # security/ethical hacking
    maltego
    tor-browser
    wireshark

    obsidian
    bruno

    cura-appimage

    # db
    dbeaver-bin

    # discord + betterdiscordctl
    # `nix run nixpkgs#betterdiscordctl install` in nix form
    # discord
    /*
      (discord.overrideAttrs (previousAttrs: {
      postInstall =
        (previousAttrs.postInstall)
        + ''
          ${pkgs.betterdiscordctl}/bin/betterdiscordctl install
        '';
    }))
    */
    # cinny-desktop
    (pkgs.discord.override {
      # remove any overrides that you don't want
      withOpenASAR = true;
      withVencord = true;
    })

    (pkgs.discord-canary.override {
    })

    plex-desktop

    gimp
    drawio
    inkscape
    fontforge-gtk

    onlyoffice-desktopeditors

    moonlight-qt
  ];

  programs = {
    firefox = {
      enable = true;
      package = pkgs.firefox-bin;
    };
  };
}
