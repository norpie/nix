{
  pkgs,
  lib,
  ...
}: {
  # immich-ml uses torch only as a test dependency of safetensors, onnx-ir and
  # onnxscript. The global rocmSupport would otherwise build ROCm torch and
  # aotriton from source. GPU inference goes through onnxruntime, which keeps ROCm.
  nixpkgs.overlays = [
    (final: prev: {
      immich-ml = prev.immich-ml.override {
        python3 = prev.python3.override {
          packageOverrides = pyFinal: pyPrev: {
            torch = pyPrev.torch.override { rocmSupport = false; };
          };
        };
      };
    })
  ];

  users = {
    groups.media = {
      name = "media";
    };
    users.immich.extraGroups = [ "render" "video" ];
    users.mediamanager = {
      isSystemUser = true;
      home = "/mnt/data/data/prowlarr";
      group = "media";
      createHome = true;
      shell = "/run/current-system/sw/bin/nologin";
    };
  };
  services = {
    postgresql.dataDir = "/mnt/data/data/immich/postgresql";
    immich = {
      enable = true;
      mediaLocation = "/mnt/data/immich-media";
      host = "";
      openFirewall = true;
      accelerationDevices = [
        "/dev/dri/renderD128"
        "/dev/kfd"
      ];
    };
    plex = {
      enable = true;
      user = "mediamanager";
      group = "media";
      dataDir = "/mnt/data/data/plex";
      extraScanners = [
        (pkgs.fetchFromGitHub {
          owner = "ZeroQI";
          repo = "Absolute-Series-Scanner";
          rev = "c5e3db9bdbcf373667afd5177834907a0d136313";
          sha256 = "sha256-/+JqTPRwN0/g1+zZg/zL80zFASZ/YWqZObWVJlIcztA=";
        })
        #(pkgs.fetchFromGitHub { # get from sops
        # owner = "";  # plex.plugins.personal.owner
        # repo = "";   # plex.plugins.personal.repo
        # rev = "";    # plex.plugins.personal.rev
        # sha256 = ""; # plex.plugins.personal.sha256
        #})
      ];
      extraPlugins = [
        (builtins.path {
          name = "Audnexus.bundle";
          path = pkgs.fetchFromGitHub {
            owner = "djdembeck";
            repo = "Audnexus.bundle";
            rev = "5bfd290e2f68020531dfbedd7f83400b322318e5";
            sha256 = "sha256-HgbPZdKZq3uT44n+4owjPajBbkEENexyPwkFuriiqU4=";
          };
        })
      ];
    };
    # bazarr = {
    #   dataDir = "/mnt/data/bazarr";
    #   enable = true;
    #   group = "media";
    #   port = 6767;
    # };
    sonarr = {
      dataDir = "/mnt/data/data/sonarr/config";
      enable = true;
      user = "mediamanager";
      group = "media";
      # port = 8989;
    };
    radarr = {
      dataDir = "/mnt/data/data/radarr/config";
      enable = true;
      user = "mediamanager";
      group = "media";
      # port = 7878;
    };
    # lidarr = {
    #   dataDir = "/mnt/data/lidarr";
    #   enable = true;
    #   group = "media";
    #   port = 8686;
    # };
    readarr = {
      dataDir = "/mnt/data/data/readarr/config";
      enable = true;
      user = "mediamanager";
      group = "media";
    };
    prowlarr = {
      # dataDir = "/mnt/data/data/prowlarr/config";
      enable = true;
      # user = "mediamanager";
      # group = "media";
    };
    seerr = {
        enable = true;
    };
    tautulli = {
        enable = true;
        dataDir = "/mnt/data/data/tautulli/config";
        configFile = "/mnt/data/data/tautulli/config/config.ini";
        user = "mediamanager";
        group = "media";
    };
  };

  systemd.services.immich-storage-setup = {
    description = "Create Immich storage directories";
    unitConfig.RequiresMountsFor = [ "/mnt/data" ];
    serviceConfig.Type = "oneshot";
    script = ''
      ${pkgs.coreutils}/bin/install -d -m 0750 -o postgres -g postgres /mnt/data/data/immich
      ${pkgs.coreutils}/bin/install -d -m 0700 -o postgres -g postgres /mnt/data/data/immich/postgresql
      ${pkgs.coreutils}/bin/install -d -m 0700 -o immich -g immich /mnt/data/immich-media
    '';
  };

  systemd.services.postgresql = {
    requires = [ "immich-storage-setup.service" ];
    after = [ "immich-storage-setup.service" ];
  };

  systemd.services.immich-server.unitConfig.RequiresMountsFor = [ "/mnt/data/immich-media" ];

  # Plex's main process exits on SIGQUIT at once, but its Script Host and
  # EasyAudioEncoder helpers ignore it, which used to hold shutdown for the
  # full 90s default before the SIGKILL.
  systemd.services.plex.serviceConfig.TimeoutStopSec = "10s";

  virtualisation.oci-containers = {
    backend = "docker";
    containers.byparr = {
      image = "ghcr.io/thephaseless/byparr@sha256:01a46a2865d9a6db5eb8ead04ec0dd33b8fbe233e8565ae70b50d4cc0af4cfb0";
      ports = ["8191:8191"];
      extraOptions = ["--shm-size=512m"];
    };
  };

  systemd.services.prowlarr = {
    serviceConfig = {
      DynamicUser = lib.mkForce false;
      User = "mediamanager";
      Group = "media";
      ExecStart = lib.mkForce "${lib.getExe pkgs.prowlarr} -nobrowser -data=/mnt/data/data/prowlarr/config";
    };
  };
}
