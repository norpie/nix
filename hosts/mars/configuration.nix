{
  pkgs,
  configLib,
  lib,
  inputs,
  ...
}: {
  imports = [
    # Hardware modules
    inputs.hardware.nixosModules.common-cpu-intel
    inputs.hardware.nixosModules.common-gpu-intel

    # Include the results of the hardware scan.
    ./hardware.nix
    inputs.hardware.nixosModules.lenovo-thinkpad-t490s

    # Load the core.
    (configLib.relativeToRoot "hosts/common/core")

    # Load services.
    (configLib.relativeToRoot "hosts/common/optional/services/audio.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/ssh.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/tailscale.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/rustdesk.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/bluetooth.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/jupiter-mounts.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/ky-devnet-client.nix")

    # (configLib.relativeToRoot "hosts/common/optional/virtualization.nix")

    # Load the optionals.
    (configLib.relativeToRoot "hosts/common/optional/desktop-apps.nix")
    (configLib.relativeToRoot "hosts/common/optional/homerow-mods.nix")
    (configLib.relativeToRoot "hosts/common/optional/desktops/hyprland-env.nix")
    # (configLib.relativeToRoot "hosts/common/optional/desktops/dwm-env.nix")
    (configLib.relativeToRoot "hosts/common/optional/claude-usage.nix")
    (configLib.relativeToRoot "hosts/common/optional/claude-notify.nix")
    (configLib.relativeToRoot "hosts/common/optional/claude-hub.nix")
    (configLib.relativeToRoot "hosts/common/optional/latex.nix")
    (configLib.relativeToRoot "hosts/common/optional/viture.nix")

    # Load user configurations.
    (configLib.relativeToRoot "hosts/common/users/norpie.nix")

    # Device specific configurations
    (configLib.relativeToRoot "hosts/mars/syncthing.nix")

    # Load miscellaneous configurations.
    (configLib.relativeToRoot "hosts/common/optional/docker.nix")
    (configLib.relativeToRoot "hosts/common/optional/remote-building-client.nix")
  ];

  viture.connector = "DP-1";

  # The orchestrator here messages jupiter's through the hubs; the pairing is `claude-hub peer add`.
  home-manager.users.norpie.services.claude-hub.peers = ["jupiter"];

  # Boot configuration
  boot.kernelModules = ["uinput"];
  boot.loader.grub.theme = pkgs.lenovo-thinkpad-grub-theme.override {
    scale = "1.5x";
    mode = "light";
  };

  services.tlp = {
    enable = true;
    settings = {
      # When should the laptop start charging the battery?
      START_CHARGE_THRESH_BAT0 = 75;
      # When should the laptop stop charging the battery?
      STOP_CHARGE_THRESH_BAT0 = 80;
      # Selects the CPU driver to be used
      CPU_DRIVER_OPMODE_ON_AC = "active";
      CPU_DRIVER_OPMODE_ON_BAT = "active";
      # Selects a CPU frequency scaling governor. "conservative" doesn't exist
      # under intel_pstate (only performance/powersave do), and TLP only writes
      # CPU_ENERGY_PERF_POLICY_* when the governor is "powersave" -- with
      # "conservative" the machine silently ran performance governor + EPP on
      # battery.
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      # Set CPU energy/performance policy
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      # Define te min/max P-state for Intel CPUs as a percentage of the available performance
      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 70;
      # Allow CPU to use the turbo boost feature
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;
      # Dynamic boost
      CPU_HWP_DYN_BOOST_ON_AC = 1;
      CPU_HWP_DYN_BOOST_ON_BAT = 0;
      USB_EXCLUDE_PHONE = 1;
      # The Fibocom L830-EB WWAN modem idles at a steady ~0.5-1 W and is rarely
      # used: keep it off at boot and on battery, re-enable on AC.
      DEVICES_TO_DISABLE_ON_STARTUP = "wwan";
      DEVICES_TO_DISABLE_ON_BAT = "wwan";
      DEVICES_TO_ENABLE_ON_AC = "wwan";
    };
  };

  # Syncthing isn't needed on battery; stop it there and resume on AC. TLP's
  # udev rule (85-tlp.rules) handles the power profile on the same events.
  services.udev.extraRules = lib.mkAfter ''
    SUBSYSTEM=="power_supply", KERNEL=="AC", ACTION=="change", ENV{POWER_SUPPLY_ONLINE}=="0", RUN+="${pkgs.systemd}/bin/systemctl stop syncthing.service"
    SUBSYSTEM=="power_supply", KERNEL=="AC", ACTION=="change", ENV{POWER_SUPPLY_ONLINE}=="1", RUN+="${pkgs.systemd}/bin/systemctl start syncthing.service"
  '';

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
    VDPAU_DRIVER = "va_gl";
  };

  systemd.services.docker.wantedBy = lib.mkForce [ ];

  # No printer on this host: CUPS (and cups-browsed) stay off entirely.

  # Don't hold boot for network-online.target; nothing on this laptop needs
  # the network before login (jupiter shares are mounted dynamically).
  systemd.services.NetworkManager-wait-online.enable = false;

  # nixpkgs.config.packageOverrides = pkgs: {
  #   intel-vaapi-driver = pkgs.intel-vaapi-driver.override {enableHybridCodec = true;};
  # };

  environment.systemPackages = with pkgs; [
    intel-gpu-tools

    prismlauncher
    horizon-launcher
  ];

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      vpl-gpu-rt
      intel-vaapi-driver
      libvdpau-va-gl
      intel-ocl
    ];
  };

  services.throttled.enable = lib.mkForce false;

  networking.hostName = "mars";
  # networking.wireless.enable = true;

  services.fprintd = {
      enable = true;
  };

  services.fwupd.enable = true;
  # Hourly metadata refresh is overkill on a laptop; every 6h is plenty.
  # The empty entry resets the package unit's OnCalendar before appending.
  systemd.timers.fwupd-refresh.timerConfig.OnCalendar = [ "" "*-*-* 0/6:00:00" ];

    services.tailscale = {
       useRoutingFeatures = lib.mkForce "client";
       extraSetFlags = lib.mkForce [
         "--advertise-exit-node=false"
         # Empty clears the exit node saved in tailscaled's state; with one set, MagicDNS skips split-DNS routes.
         "--exit-node="
       ];
     };

  # Forces a reset for specified bluetooth usb dongle.
  systemd.services.fix-generic-usb-bluetooth-dongle = {
    description = "Fixes for generic USB bluetooth dongle.";
    wantedBy = ["post-resume.target"];
    after = ["post-resume.target"];
    script = builtins.readFile ./scripts/hack.usb.reset;
    scriptArgs = "8087:0aaa"; # Vendor ID and Product ID here
    serviceConfig.Type = "oneshot";
  };

  systemd.services.trackpoint-buttons-only = {
    description = "Keep ThinkPad upper buttons while filtering faulty TrackPoint motion";
    wantedBy = ["multi-user.target"];
    after = ["systemd-udevd.service"];
    serviceConfig = {
      ExecStart = "${pkgs.python3}/bin/python3 ${./scripts/trackpoint-buttons.py}";
      Restart = "always";
      RestartSec = "5s";
    };
  };

  # The hyprland wayland-session profile (graphical-desktop) enables
  # speech-dispatcher by default; nothing on this host uses TTS, and the daemon
  # stays resident with all its output modules loaded once anything touches it.
  services.speechd.enable = false;

  programs.kdeconnect.enable = true;
}
