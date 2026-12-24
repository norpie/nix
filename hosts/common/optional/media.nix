{inputs, ...}: {
  home-manager.users.norpie = {
    imports = [inputs.media.homeManagerModules.default];
    # Uses ~/.local/share/media and the media.toml there, which holds the API keys and isn't managed here.
    services.media = {
      enable = true;
      backupDir = "/mnt/data/media-backup";
    };
  };
}
