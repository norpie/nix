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

    ## VITURE Luma Ultra
    # Vendor USB device libglasses.so drives (35ca:1104 glasses, 35ca:1102 mic).
    # Without write access to the USB node, libusb control transfers fail and the
    # SDK crashes. GROUP="plugdev" grants access race-free at boot (uaccess alone
    # loses the race: the device enumerates before the seat0 session is active, so
    # no ACL is applied and nothing re-applies it on session activation).
    SUBSYSTEM=="usb", ATTR{idVendor}=="35ca", MODE="0660", GROUP="plugdev", TAG+="uaccess"
  '';

  # VITURE Luma Ultra (DP-3): advertise a non-desktop (Head-Mounted VR) EDID so
  # the compositor hands the connector to the DRM-lease pool instead of using it
  # as a desktop output (no invisible desktop region / stranded cursor). The
  # patched EDID keeps the stock base + CTA blocks and appends a DisplayID 2.0
  # base section with Primary Use Case = 7 (HMD VR) -- the flag the kernel keys
  # drm_display_info.non_desktop off. Reverts fully if DP-3 ever renames.
  #
  # It also adds the four 3840-wide side-by-side stereo timings (3840x1080@60/90 and
  # 3840x1200@60/90) and raises the max-dotclock / max-TMDS ceilings to 500 MHz so the
  # 90 Hz ones (up to 495 MHz) are offered. Feeding a 3840-wide SBS frame +
  # set_display_mode(Stereo*) is what actually engages per-eye stereo on Luma Ultra
  # (3840x1080@60 measured; the others are advertised for characterization -- see
  # xr-shell-findings.md). Without a 3840-wide mode the host can only send 1920-wide
  # and the glasses revert to mono.
  hardware.display.outputs."DP-3".edid = "viture-nondesktop.bin";
  hardware.display.edid.packages = [
    (pkgs.runCommand "viture-luma-edid" { } ''
      mkdir -p "$out/lib/firmware/edid"
      echo 'AP///////wAO1DMxAIiIiCAhAQOAEAp4CuL1p1RJmSMQUFQAAAABAQEBAQEBAQEBAQEBAQEBAjqAGHE4LUDoEEUAgDh0AAAe5FeAUHCwMkAgBpUAgLB0AAAeAAAA/ABWSVRVUkUKICAgICAgAAAA/QA4eDKgMgAKICAgICAgAn8CAxT3IwkHB4MBAABnAwwAAQAAZAR0ADDyOC1A0CBFQIA4dAAAHgauADDyOC1A0CBFQIA4dAAAHuiAADDysDJA0CCVQICwdAAAHlzBADDysDJA0CCVQICwdAAAHgNXgBhxOC1A6BBFAIA4dAAAHgAAAAAAAAAAAAAAAAAAAAAAdXAgAwcAIAAAtgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACQ' | base64 -d > "$out/lib/firmware/edid/viture-nondesktop.bin"
    '')
  ];
}
