{...}: {
  wayland.windowManager.hyprland.extraLuaFiles."startup" = {
    autoLoad = true;
    content = ''
      hl.on("hyprland.start", function()
        hl.exec_cmd("hyprlock")
        hl.exec_cmd("/home/norpie/.config/hypr/init.sh")
        hl.exec_cmd("wayland-pipewire-idle-inhibit")
        hl.exec_cmd("hyprpaper")
        hl.exec_cmd("hyprpolkitagent")
        hl.exec_cmd("hyprsunset")
        hl.exec_cmd("wl-paste --watch cliphist store")
        hl.exec_cmd("sleep 1; reload waybar")
        hl.exec_cmd("sleep 1; monitor layout default")
      end)

      hl.on("config.reloaded", function()
        hl.exec_cmd("monitor layout default")
      end)
    '';
  };
}
