{inputs, ...}: {
  home-manager.users.norpie = {
    imports = [inputs.claude-stuff.homeManagerModules.default];
    programs.claude-workflow.enable = true;
    services.claude-usage = {
      enable = true;
      # Synced by syncthing between the machines, so each forecasts from all of them.
      sharedDir = "/home/norpie/persist/claude-usage";
    };
  };
}
