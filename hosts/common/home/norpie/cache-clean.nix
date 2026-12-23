{config, pkgs, ...}: let
  # Cache dirs whose contents are regenerable on demand; entries untouched
  # for a week are removed. ms-playwright is excluded: it holds browser
  # binaries that are expensive to re-download.
  cacheDirs = [
    ".cache/google-chrome-headless"
    ".cache/npm"
    ".cache/mozilla"
    ".npm"
  ];
  cleanScript = pkgs.writeShellScript "cache-clean" ''
    ${builtins.concatStringsSep "\n" (map (d: ''
      dir="${config.home.homeDirectory}/${d}"
      # Top-level entries idle for over a week go entirely; older files left
      # inside kept directories are removed, then emptied directories pruned.
      if [ -d "$dir" ]; then
        find "$dir" -mindepth 1 -maxdepth 1 -mtime +7 -exec rm -rf {} +
        find "$dir" -mindepth 1 -type f -mtime +7 -delete
        find "$dir" -mindepth 1 -depth -type d -empty -delete
      fi
    '') cacheDirs)}
  '';
in {
  systemd.user.timers.cache-clean = {
    Unit.Description = "Weekly cache cleanup";
    Timer = {
      OnCalendar = "weekly";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  systemd.user.services.cache-clean = {
    Service = {
      Type = "oneshot";
      ExecStart = cleanScript;
    };
  };

  # Delegates to the user's own cleanup script (docker build cache, unused
  # images, stopped containers, unused networks; volumes are never touched).
  systemd.user.timers.cleanup-docker = {
    Unit.Description = "Weekly docker cleanup";
    Timer = {
      OnCalendar = "weekly";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  systemd.user.services.cleanup-docker = {
    Service = {
      Type = "oneshot";
      ExecStart = "${config.home.homeDirectory}/.local/bin/cleanup docker";
    };
  };
}