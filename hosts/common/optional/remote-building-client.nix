{lib, ...}: let
  buildHosts = ["jupiter.local" "jupiter.vpn"];
in {
  nix = {
    settings = {
      trusted-users = ["nixremote"];
    };
    buildMachines = map (hostName: {
      inherit hostName;
      system = "x86_64-linux";
      protocol = "ssh-ng";
      sshUser = "nixremote";
      sshKey = "/root/.ssh/nixremote";
      maxJobs = 1;
      speedFactor = 1;
      supportedFeatures = ["nixos-test" "benchmark" "big-parallel" "kvm"];
    }) buildHosts;
    distributedBuilds = true;
  };

  # Configure SSH for root to connect to build machines
  programs.ssh.extraConfig = ''
    Match host jupiter.local,jupiter.vpn localuser root
        User nixremote
        IdentityFile /root/.ssh/nixremote
        StrictHostKeyChecking accept-new
        IdentitiesOnly yes
  '';
}
