{...}: {
  networking = {
    networkmanager.enable = true;
    firewall.enable = false;
    hosts = {
      "100.125.116.5" = ["jupiter.vpn"];
      "100.83.62.23" = ["mars.vpn"];
      "0.0.0.0" = ["apresolve.spotify.com" "paradise-s1.battleye.com" "test-s1.battleye.com" "paradiseenhanced-s1.battleye.com"];
      "::0" = ["apresolve.spotify.com"];
    };
  };
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.

  # Enable avahi (mDNS) network service discovery.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    openFirewall = true;
    publish = {
      enable = true;
      userServices = true;
    };
  };
  services.gvfs = {
    enable = true;
  };
}
