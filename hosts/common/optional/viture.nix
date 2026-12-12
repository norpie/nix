{ config, lib, pkgs, ... }: {
  options.viture.connector = lib.mkOption {
    type = lib.types.str;
    example = "DP-3";
    description = ''
      DRM connector the VITURE Luma Ultra is plugged into. The override applies
      to whatever display is on this connector, and silently stops applying if
      the glasses enumerate under another name.
    '';
  };

  config = {
    ## VITURE Luma Ultra
    # Vendor USB device libglasses.so drives (35ca:1104 glasses, 35ca:1102 mic).
    # Without write access to the USB node, libusb control transfers fail and the
    # SDK crashes. GROUP="plugdev" grants access race-free at boot (uaccess alone
    # loses the race: the device enumerates before the seat0 session is active, so
    # no ACL is applied and nothing re-applies it on session activation).
    services.udev.extraRules = ''
      SUBSYSTEM=="usb", ATTR{idVendor}=="35ca", MODE="0660", GROUP="plugdev", TAG+="uaccess"
    '';
    users.groups.plugdev = {};
    users.users.norpie.extraGroups = [ "plugdev" ];

    # Advertise a non-desktop (Head-Mounted VR) EDID so the compositor hands the
    # connector to the DRM-lease pool instead of using it as a desktop output (no
    # invisible desktop region / stranded cursor). The patched EDID keeps the stock
    # base + CTA blocks and appends a DisplayID 2.0 base section with Primary Use
    # Case = 7 (HMD VR) -- the flag the kernel keys drm_display_info.non_desktop off.
    #
    # It also adds the four 3840-wide side-by-side stereo timings (3840x1080@60/90 and
    # 3840x1200@60/90) and raises the max-dotclock / max-TMDS ceilings to 500 MHz so the
    # 90 Hz ones (up to 495 MHz) are offered. Feeding a 3840-wide SBS frame +
    # set_display_mode(Stereo*) is what actually engages per-eye stereo on Luma Ultra
    # (3840x1080@60 measured; the others are advertised for characterization -- see
    # xr-shell-findings.md). Without a 3840-wide mode the host can only send 1920-wide
    # and the glasses revert to mono.
    hardware.display.outputs.${config.viture.connector}.edid = "viture-nondesktop.bin";
    hardware.display.edid.packages = [
      (pkgs.runCommand "viture-luma-edid" { } ''
        mkdir -p "$out/lib/firmware/edid"
        echo 'AP///////wAO1DMxAIiIiCAhAQOAEAp4CuL1p1RJmSMQUFQAAAABAQEBAQEBAQEBAQEBAQEBAjqAGHE4LUDoEEUAgDh0AAAe5FeAUHCwMkAgBpUAgLB0AAAeAAAA/ABWSVRVUkUKICAgICAgAAAA/QA4eDKgMgAKICAgICAgAn8CAxT3IwkHB4MBAABnAwwAAQAAZAR0ADDyOC1A0CBFQIA4dAAAHgauADDyOC1A0CBFQIA4dAAAHuiAADDysDJA0CCVQICwdAAAHlzBADDysDJA0CCVQICwdAAAHgNXgBhxOC1A6BBFAIA4dAAAHgAAAAAAAAAAAAAAAAAAAAAAdXAgAwcAIAAAtgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACQ' | base64 -d > "$out/lib/firmware/edid/viture-nondesktop.bin"
      '')
    ];
  };
}
