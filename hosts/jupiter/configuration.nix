{
  configLib,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    # Hardware modules
    inputs.hardware.nixosModules.common-cpu-amd
    inputs.hardware.nixosModules.common-gpu-amd
    (configLib.relativeToRoot "hosts/common/optional/amd.nix")

    # Include the results of the hardware scan.
    ./hardware.nix

    # Load the core.
    (configLib.relativeToRoot "hosts/common/core")

    # Load services.
    (configLib.relativeToRoot "hosts/common/optional/services/ai.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/hipfire.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/audio.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/printing.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/ssh.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/tailscale.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/bluetooth.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/rustdesk.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/media.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/vaultwarden.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/search.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/nas.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/qbittorrent.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/ntfy.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/ky-devnet.nix")
    # (configLib.relativeToRoot "hosts/common/optional/services/deluge.nix")

    # Load the optionals.
    # (configLib.relativeToRoot "hosts/common/optional/desktops/dwm-env.nix")
    (configLib.relativeToRoot "hosts/common/optional/desktops/hyprland-env.nix")
    (configLib.relativeToRoot "hosts/common/optional/docker.nix")
    (configLib.relativeToRoot "hosts/common/optional/learning.nix")
    (configLib.relativeToRoot "hosts/common/optional/latex.nix")

    # Load apps.
    (configLib.relativeToRoot "hosts/common/optional/desktop-apps.nix")
    (configLib.relativeToRoot "hosts/common/optional/apps/gaming.nix")
    (configLib.relativeToRoot "hosts/common/optional/vr.nix")
    (configLib.relativeToRoot "hosts/common/optional/viture.nix")
    (configLib.relativeToRoot "hosts/common/optional/claude-usage.nix")
    (configLib.relativeToRoot "hosts/common/optional/claude-notify.nix")
    (configLib.relativeToRoot "hosts/common/optional/claude-hub.nix")
    (configLib.relativeToRoot "hosts/common/optional/media.nix")
    (configLib.relativeToRoot "hosts/common/optional/inference.nix")

    # Load miscellaneous configurations.
    (configLib.relativeToRoot "hosts/common/optional/virtualization.nix")
    (configLib.relativeToRoot "hosts/common/optional/logitech.nix")
    (configLib.relativeToRoot "hosts/common/optional/gwolves-mouse.nix")
    (configLib.relativeToRoot "hosts/common/optional/hyperx-headset.nix")

    # Load user configurations.
    (configLib.relativeToRoot "hosts/common/users/norpie.nix")

    # Device specific configuration.
    (configLib.relativeToRoot "hosts/jupiter/syncthing.nix")
    (configLib.relativeToRoot "hosts/jupiter/auto-update-flake.nix")
    (configLib.relativeToRoot "hosts/jupiter/fan-control.nix")

    # Remote building server
    (configLib.relativeToRoot "hosts/common/optional/remote-building-server.nix")
  ];

  viture.connector = "DP-3";

  # Boot configuration
  boot.loader.grub.theme = pkgs.matrix-grub-theme.override {
    variant = "window";
    resolution = "1080p";
  };

  # tandem gives the GPU its title memory through udmabuf, which allows 64 MiB per buffer by default.
  # The root WD SN770 dropped off the bus (CSTS=0xffffffff, D3cold -> D0 failed) and panicked the box; these keep it out of low-power states.
  boot.kernelParams = [
    "udmabuf.size_limit_mb=16384"
    "amdgpu.vm_update_mode=3"
    "nvme_core.default_ps_max_latency_us=0"
    "pcie_aspm=off"
  ];
  # Wine uses /dev/ntsync for the title's waits and events when it exists; without it each is a wineserver call.
  boot.kernelModules = [ "ntsync" ];


  networking.hostName = "jupiter";

  # Extra swap space for memory spikes. The existing swap partition is in hardware.nix.
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024; # MiB
    }
  ];

  services.fwupd.enable = true;

  environment.systemPackages = with pkgs; [
    javaPackages.compiler.temurin-bin.jre-25
    # surrealdb
    obs-studio
    audacity
    lsof

    jetbrains.idea

    super-slicer-latest
    (pkgs.symlinkJoin {
      name = "cura-appimage-wrapped";
      paths = [ pkgs.cura-appimage ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/cura \
          --add-flags "-platformtheme gtk3"
      '';
    })
        # openscad-unstable

    # android-studio-full
    # androidenv.androidPkgs.tools
    # androidenv.androidPkgs.androidsdk
    # androidenv.androidPkgs.ndk-bundle
    # androidenv.androidPkgs.emulator
    # androidenv.androidPkgs.platform-tools
  ];

  # Backup /mnt/data/pix to /mnt/media/pix automatically daily with rsync.
  systemd.timers."backup-pix" = {
    description = "Backup /mnt/data/pix to /mnt/media/pix";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
      Unit = "backup-pix.service";
    };
  };

  systemd.services."backup-pix" = {
    description = "Backup /mnt/data/pix to /mnt/media/pix";
    script = ''
        set -eu
        ${pkgs.rsync}/bin/rsync -av --delete /mnt/data/pix/ /mnt/media/pix/
    '';
    serviceConfig = {
      Type = "oneshot";
      User = "mediamanager";
    };
  };

  # Remove /tmp entries nothing has touched in over a day. Dotted entries
  # (X11/wayland sockets), the private /tmp of running services
  # (systemd-private-*) and anything containing a socket or fifo (tmux servers,
  # long-running daemons) are left alone.
  systemd.timers."tmp-clean" = {
    description = "Clean stale /tmp entries";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
      Unit = "tmp-clean.service";
    };
  };

  systemd.services."tmp-clean" = {
    description = "Clean stale /tmp entries";
    script = ''
        set -eu
        find /tmp -mindepth 1 -maxdepth 1 -not -name '.*' -not -name 'systemd-private-*' | while read -r entry; do
          if [ -n "$(find "$entry" -maxdepth 4 \( -type s -o -type p \) -print -quit 2>/dev/null)" ]; then
            continue
          fi
          if [ -z "$(find "$entry" -maxdepth 3 -newermt '-24 hours' -print -quit 2>/dev/null)" ]; then
            rm -rf -- "$entry"
          fi
        done
    '';
    serviceConfig = {
      Type = "oneshot";
    };
  };

  # Cap the journal; it had grown to 4G.
  systemd.timers."journal-vacuum" = {
    description = "Vacuum the systemd journal to 500M";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
      Unit = "journal-vacuum.service";
    };
  };

  systemd.services."journal-vacuum" = {
    description = "Vacuum the systemd journal to 500M";
    script = ''
        set -eu
        ${pkgs.systemd}/bin/journalctl --vacuum-size=500M
    '';
    serviceConfig = {
      Type = "oneshot";
    };
  };
}
