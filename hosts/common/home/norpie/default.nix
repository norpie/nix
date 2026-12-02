{...}: {
  imports = [
    ./shell/fish
    ./shell/starship
    ./wm/hyprland
    ./theming.nix
  ];

  home.stateVersion = "25.05";
}
