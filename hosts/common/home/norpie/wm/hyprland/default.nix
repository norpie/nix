{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    ./colors.nix
    ./settings.nix
    ./keybindings.nix
    ./window-rules.nix
    ./startup.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";

    # plugins = with pkgs.hyprlandPlugins; [
    #   hyprgrass
    # ];

    extraLuaFiles."hyprsplit/init" = {
      autoLoad = false;
      content = builtins.readFile "${inputs.hyprsplit.outPath}/init.lua";
    };
  };
}
