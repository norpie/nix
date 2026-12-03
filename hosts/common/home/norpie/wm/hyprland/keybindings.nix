{...}: {
  wayland.windowManager.hyprland.extraLuaFiles."keybindings" = {
    autoLoad = true;
    content = ''
      local hs = require("hyprsplit")

      hs.config({ num_workspaces = 9 })

      local exec = function(command)
        return hl.dsp.exec_cmd(command)
      end

      -- Application launchers
      hl.bind("SUPER + SPACE", exec("rofi -show run"))
      hl.bind("SUPER + SHIFT + SPACE", exec([[rofi -show run -run-command 'sudo {cmd}']]))

      -- Rofi utilities
      hl.bind("SUPER + A", exec("rofi-appimage"))
      hl.bind("SUPER + G", exec("rofi-steam"))
      hl.bind("SUPER + I", exec("rofi-insert"))
      hl.bind("SUPER + O", exec("rofi-output"))
      hl.bind("SUPER + D", exec("rofi-drag"))

      -- Bluetooth
      hl.bind("SUPER + B", exec("rofi-bluetooth-connect"))
      hl.bind("SUPER + SHIFT + B", exec("rofi-bluetooth-disconnect"))

      -- System
      hl.bind("SUPER + R", exec("/home/norpie/.local/bin/dictation-launch"))
      hl.bind("SUPER + SHIFT + R", exec("rofi-restart"))
      hl.bind("SUPER + F4", exec("rofi-power"))

      -- Terminal
      hl.bind("SUPER + Return", exec("alacritty -e tmux-session"))

      -- Brightness
      hl.bind("XF86MonBrightnessUp", exec("brightness -i 5"))
      hl.bind("XF86MonBrightnessDown", exec("brightness -d 5"))

      -- Application shortcuts
      hl.bind("SUPER + C", exec("librewolf"))
      hl.bind("SUPER + S", exec("alacritty -e tmux new-session -A -s ncspot ncspot"))
      hl.bind("SUPER + W", exec("wallpaper --gui"))
      hl.bind("SUPER + P", exec("system-config-printer"))
      hl.bind("SUPER + M", exec("rofi-mount"))
      hl.bind("SUPER + U", exec("rofi-unmount"))

      -- Clipboard management
      hl.bind("SUPER + V", exec("cliphist list | rofi -dmenu | cliphist decode | wl-copy"))
      hl.bind("SUPER + SHIFT + V", exec("cliphist wipe"))
      hl.bind("SUPER + SHIFT + S", exec("screenshot"))
      hl.bind("SUPER + SHIFT + P", exec("hyprpicker-rofi"))

      -- Window management
      hl.bind("SUPER + Q", hl.dsp.window.close())
      hl.bind("SUPER + SHIFT + C", hl.dsp.exit())
      hl.bind("SUPER + F", hl.dsp.window.fullscreen({ action = "toggle" }))
      hl.bind("SUPER + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))

      -- Move focus (falls back to the adjacent monitor at an edge)
      hl.bind("SUPER + K", hl.dsp.focus({ direction = "down" }))
      hl.bind("SUPER + L", hl.dsp.focus({ direction = "up" }))
      hl.bind("SUPER + J", hl.dsp.focus({ direction = "left" }))
      hl.bind("SUPER + semicolon", hl.dsp.focus({ direction = "right" }))

      -- Move window to adjacent monitor
      hl.bind("SUPER + SHIFT + J", hl.dsp.window.move({ monitor = "l" }))
      hl.bind("SUPER + SHIFT + semicolon", hl.dsp.window.move({ monitor = "r" }))

      -- Workspaces
      for workspace = 1, 9 do
        hl.bind("SUPER + " .. workspace, hs.dsp.focus({ workspace = workspace }))
        hl.bind("SUPER + SHIFT + " .. workspace, hs.dsp.window.move({ workspace = workspace, follow = false }))
      end

      -- Additional dwm-like bindings
      hl.bind("SUPER + Tab", hl.dsp.focus({ workspace = "previous" }))
      hl.bind("SUPER + SHIFT + P", hl.dsp.layout("swapwithmaster"))

      -- Scroll through existing workspaces
      hl.bind("SUPER + mouse_down", hs.dsp.focus({ workspace = "e+1" }))
      hl.bind("SUPER + mouse_up", hs.dsp.focus({ workspace = "e-1" }))

      -- Media keys
      hl.bind("XF86AudioRaiseVolume", exec("volume -i 5"))
      hl.bind("XF86AudioLowerVolume", exec("volume -d 5"))
      hl.bind("XF86AudioMute", exec("volume -m"))
      hl.bind("XF86AudioPlay", exec("media play-pause"))
      hl.bind("XF86AudioPause", exec("media pause"))
      hl.bind("XF86AudioStop", exec("media stop"))
      hl.bind("XF86AudioNext", exec("media next"))
      hl.bind("XF86AudioPrev", exec("media prev"))

      -- Mouse bindings
      hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
    '';
  };

  /*
    wayland.windowManager.hyprland.extraLuaFiles."hyprgrass" = {
      autoLoad = true;
      content = ''
        local hs = require("hyprsplit")

        local dispatch = function(dispatcher)
          return function()
            hl.dispatch(dispatcher)
          end
        end

        hl.plugin.hyprgrass.gesture {
          pattern = { kind = "swipe", fingers = 4, direction = "down" },
          action = dispatch(hl.dsp.window.close()),
        }

        hl.plugin.hyprgrass.gesture {
          pattern = { kind = "tap", fingers = 3 },
          action = dispatch(hl.dsp.exec_cmd("rofi -show drun")),
        }

        hl.plugin.hyprgrass.gesture {
          pattern = { kind = "edge", origin = "right", direction = "left" },
          action = dispatch(hs.dsp.focus({ workspace = "+1" })),
        }

        hl.plugin.hyprgrass.gesture {
          pattern = { kind = "edge", origin = "left", direction = "right" },
          action = dispatch(hs.dsp.focus({ workspace = "-1" })),
        }
      '';
    };
  */
}
