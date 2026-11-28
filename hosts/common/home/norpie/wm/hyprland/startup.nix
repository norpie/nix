{...}: {
  wayland.windowManager.hyprland.extraLuaFiles."startup" = {
    autoLoad = true;
    content = ''
      -- start-hyprland passes --locked when it restarts a Hyprland that
      -- crashed while locked.
      local function started_locked()
        local f = io.open("/proc/self/cmdline", "rb")
        if not f then return false end
        local cmdline = f:read("a")
        f:close()
        for arg in cmdline:gmatch("[^%z]+") do
          if arg == "--locked" then return true end
        end
        return false
      end

      -- greetd autologins on boot, so the first start needs a lock. Crash
      -- restarts by start-hyprland keep the lock state they crashed with.
      local function should_lock()
        if started_locked() then return true end
        local marker = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hyprland-started"
        local f = io.open(marker, "r")
        if f then
          f:close()
          return false
        end
        f = io.open(marker, "w")
        if f then f:close() end
        return true
      end

      hl.on("hyprland.start", function()
        if should_lock() then
          hl.exec_cmd("hyprlock")
        end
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
