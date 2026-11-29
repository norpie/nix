{inputs, ...}: {
  home-manager.users.norpie = {
    imports = [inputs.claude-stuff.homeManagerModules.default];
    services.claude-usage.enable = true;
  };
}
