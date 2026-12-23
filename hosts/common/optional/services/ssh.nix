{lib, ...}: let
  # Hybrid post-quantum key exchange only; classical-only peers are refused.
  kexAlgorithms = [
    "mlkem768x25519-sha256"
    "sntrup761x25519-sha512"
    "sntrup761x25519-sha512@openssh.com"
  ];
in {
  # Enable the OpenSSH daemon.
  services.openssh = {
      enable = true;
      hostKeys = [
        {
          type = "mldsa44-ed25519";
          path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        }
        {
          type = "ed25519";
          path = "/etc/ssh/ssh_host_ed25519_key";
        }
      ];
      settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = false;
          KexAlgorithms = kexAlgorithms;
      };
  };
  programs.ssh = {
    startAgent = true;
    # Each user's client config lives in ~/.config/ssh instead of ~/.ssh. It
    # must come first: ssh keeps the first value it sees for each option, and
    # a later Host block would scope the Include to that host only. ssh exits if
    # an included file belongs to another user, even inside a non-matching
    # Match block, so the path has to depend on who runs it.
    extraConfig = lib.mkBefore "Include /home/%u/.config/ssh/config";
    inherit kexAlgorithms;
    hostKeyAlgorithms = ["^ssh-mldsa44-ed25519"];
  };
}
