{ config, pkgs, ... }:
let
  # Older OpenVR games (including Half-Life VR) load a 32-bit vrclient.so.
  xrizerMultilib = pkgs.symlinkJoin {
    name = "xrizer-multilib-${pkgs.xrizer.version}";
    paths = [ pkgs.xrizer pkgs.pkgsi686Linux.xrizer ];
    postBuild = ''
      test -e "$out/lib/xrizer/bin/vrclient.so"
      test -e "$out/lib/xrizer/bin/linux64/vrclient.so"
    '';
  };
  wivrn32 = (pkgs.pkgsi686Linux.wivrn.override {
    clientLibOnly = true;
    cudaSupport = false;
    ovrCompatSearchPaths = "";
  }).overrideAttrs (old: {
    # Until the Nixpkgs dependency fix is in our pinned input: the runtime
    # library does not use adb (only the dashboard needs Android tools).
    buildInputs = builtins.filter
      (p: pkgs.lib.getName p != "android-tools")
      old.buildInputs;
  });
  wivrnMultilib = (pkgs.wivrn.override {
    ovrCompatSearchPaths = "${xrizerMultilib}/lib/xrizer";
  }).overrideAttrs (old: {
    # WiVRn discovers manifests under its own install prefix and registers both
    # architectures on connection, restoring the previous runtimes on disconnect.
    postInstall = (old.postInstall or "") + ''
      ln -s ${wivrn32}/share/openxr/1/openxr_wivrn.i686.json \
        "$out/share/openxr/1/openxr_wivrn.i686.json"
    '';
  });
in {
  # Quest streaming; WiVRn selects the VR runtimes while a headset is connected.
  services.wivrn = {
    enable = true;
    package = wivrnMultilib;
    autoStart = true;
    openFirewall = true;
    steam = {
      # Keep the existing Steam wrapper and its relocated home directory.
      package = config.programs.steam.package;
      importOXRRuntimes = true;
    };
  };

  home-manager.users.norpie = { config, lib, ... }: let
    steamVRBin = "${config.home.homeDirectory}/.local/share/Steam/steamapps/common/SteamVR/bin";
    skipSetup = pkgs.writeShellScript "steamvr-skip-setup" ''
      exec ${pkgs.python3}/bin/python3 ${./steamvr-skip-setup.py} "${steamVRBin}/vrstartup.sh"
    '';
  in {
    # Steam's VR flag is stored in shortcuts.vdf, but WiVRn does not show these
    # non-Steam shortcuts in its app launcher. Publish marked shortcuts there.
    systemd.user.services.wivrn-steam-shortcuts = {
      Unit.Description = "Sync VR-marked non-Steam shortcuts to WiVRn";
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.python3}/bin/python3 ${./steam-wivrn-shortcuts.py}";
      };
      Install.WantedBy = [ "default.target" ];
    };
    systemd.user.timers.wivrn-steam-shortcuts = {
      Unit.Description = "Refresh WiVRn non-Steam shortcuts";
      Timer = {
        OnBootSec = "1min";
        OnUnitActiveSec = "1min";
        Unit = "wivrn-steam-shortcuts.service";
      };
      Install.WantedBy = [ "timers.target" ];
    };

    # Steam Link can launch SteamVR from the Quest without a desktop dialog.
    # This skips only the setcap setup, and does not enable async reprojection.
    home.activation.steamvrSkipSetup = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${skipSetup}
    '';
    systemd.user.services.steamvr-skip-setup = {
      Unit.Description = "Skip interactive SteamVR capability setup on NixOS";
      Service = {
        Type = "oneshot";
        ExecStart = "${skipSetup}";
      };
      Install.WantedBy = [ "default.target" ];
    };
    systemd.user.paths.steamvr-skip-setup = {
      Unit.Description = "Reapply SteamVR setup workaround after updates";
      Path.PathChanged = [ steamVRBin "${steamVRBin}/vrstartup.sh" ];
      Install.WantedBy = [ "default.target" ];
    };
  };

  # SlimeVR udev rules (equivalent of 69-slimevr-devices.rules shipped with SlimeVR)
  services.udev.extraRules = ''
    ## QinHeng
    # CH340
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7522", MODE="0660", TAG+="uaccess"
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", MODE="0660", TAG+="uaccess"
    # CH341
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="5523", MODE="0660", TAG+="uaccess"
    # CH343
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="55d3", MODE="0660", TAG+="uaccess"
    # CH9102x
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="55d4", MODE="0660", TAG+="uaccess"

    ## Silabs
    # CP210x
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="10c4", ATTRS{idProduct}=="ea60", MODE="0660", TAG+="uaccess"

    ## Espressif
    # ESP32-S3 / ESP32-C3 / ESP32-C5 / ESP32-C6 / ESP32-C61 / ESP32-H2 / ESP32-P4
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="303a", ATTRS{idProduct}=="1001", MODE="0660", TAG+="uaccess"
    # ESP32-S2
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="303a", ATTRS{idProduct}=="0002", MODE="0660", TAG+="uaccess"

    ## FTDI
    # FT232BM/L/Q, FT245BM/L/Q
    # FT232RL/Q, FT245RL/Q
    # VNC1L with VDPS Firmware
    # VNC2 with FT232Slave
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="0403", ATTRS{idProduct}=="6001", MODE="0660", TAG+="uaccess"

    ## SlimeVR
    # smol slime dongle
    SUBSYSTEM=="usb", ATTR{idVendor}=="1209", ATTR{idProduct}=="7690", MODE="0660", TAG+="uaccess"
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1209", ATTRS{idProduct}=="7690", MODE="0660", TAG+="uaccess"
  '';
}
