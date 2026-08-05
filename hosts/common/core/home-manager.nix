{inputs, ...}: {
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = {inherit inputs;};
  # Required with useUserPackages so xdg portal definitions and DE-provided
  # configs get linked into the system profile.
  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
  ];
  home-manager.users.norpie = import ../home/norpie;
}
