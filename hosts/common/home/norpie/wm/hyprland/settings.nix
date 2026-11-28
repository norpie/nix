{...}: {
  wayland.windowManager.hyprland.settings = {
    env = [
      { _args = [ "XCURSOR_THEME" "Vanilla-DMZ" ]; }
      { _args = [ "XCURSOR_SIZE" "24" ]; }
    ];

    config = {
      general = {
        gaps_in = 5;
        gaps_out = 8;
        border_size = 0;
        col = {
          active_border = "rgba(005577ee)";
          inactive_border = "rgba(444444aa)";
        };
        layout = "master";
        allow_tearing = false;
      };

      decoration = {
        rounding = 5;
        shadow = {
          enabled = true;
          range = 4;
          render_power = 3;
          color = "rgba(1a1a1aee)";
        };
      };

      animations.enabled = true;

      master = {
        new_status = "slave";
        new_on_top = true;
        mfact = 0.50;
      };

      ecosystem.no_update_news = true;
      ecosystem.no_donation_nag = true;

      misc = {
        force_default_wallpaper = -1;
        disable_hyprland_logo = false;
        mouse_move_enables_dpms = true;
        key_press_enables_dpms = true;
        anr_missed_pings = 20;
      };

      input = {
        kb_layout = "us";
        kb_variant = "";
        kb_model = "";
        kb_options = "caps:escape";
        kb_rules = "";
        follow_mouse = 1;
        sensitivity = 0;
        accel_profile = "flat";

        touchpad.natural_scroll = false;
        touchdevice = {
          transform = 0;
          output = "[[Auto]]";
          enabled = true;
        };
      };

    };
  };

  wayland.windowManager.hyprland.extraLuaFiles."animations" = {
    autoLoad = true;
    content = ''
      hl.curve("myBezier", {
        type = "bezier",
        points = { { 0.05, 0.9 }, { 0.1, 1.05 } },
      })

      hl.animation({ leaf = "windows", enabled = true, speed = 7, bezier = "myBezier" })
      hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
      hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "default" })
      hl.animation({ leaf = "borderangle", enabled = true, speed = 8, bezier = "default" })
      hl.animation({ leaf = "fade", enabled = true, speed = 7, bezier = "default" })
      hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "default" })
    '';
  };

  wayland.windowManager.hyprland.extraLuaFiles."devices" = {
    autoLoad = true;
    content = ''
      hl.device({
        name = "logitech-g502-1",
        sensitivity = -0.5,
        accel_profile = "flat",
      })

      hl.device({
        name = "g-wolves-g-wolves-hsk-pro-8k-receiver-n",
        sensitivity = -0.7,
        accel_profile = "flat",
      })

      hl.device({
        name = "g-wolves-g-wolves-hsk-pro-8k-wireless-mouse-n",
        sensitivity = -0.7,
        accel_profile = "flat",
      })

      hl.device({
        name = "g-wolves-g-wolves-fenrir-pro-8k-receiver-n",
        sensitivity = -0.7,
        accel_profile = "flat",
      })

      hl.device({
        name = "g-wolves-g-wolves-fenrir-pro-8k-wireless-mouse-n",
        sensitivity = -0.7,
        accel_profile = "flat",
      })
    '';
  };
}
