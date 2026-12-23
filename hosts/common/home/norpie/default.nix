{...}: {
  imports = [
    ./shell/fish
    ./shell/starship
    ./wm/hyprland
    ./theming.nix
    ./cache-clean.nix
  ];

  home.stateVersion = "25.05";
}
