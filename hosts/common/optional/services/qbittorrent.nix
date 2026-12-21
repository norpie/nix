{lib, ...}: let
  domain = "jupiter.tail9cc75d.ts.net";
  certificateDirectory = "/var/lib/vaultwarden-tls";
in {
  services.qbittorrent = {
    enable = true;
    user = "mediamanager";
    group = "media";
    profileDir = "/mnt/data/data/qbittorrent";
    webuiPort = 9999;
    torrentingPort = 6881;
    extraArgs = [
      "--confirm-legal-notice"
    ];
  };

  systemd.services.qbittorrent.serviceConfig = {
    ProtectHome = lib.mkForce "no";
    # Qt only discards a stale lockfile if it can read /proc/<pid> of the old
    # holder. With "invisible" the service exits silently after an unclean
    # shutdown.
    ProtectProc = lib.mkForce "default";
  };

  # Reuse the Tailscale certificate renewed by vaultwarden.nix. Keep TLS at
  # nginx so the qBittorrent service does not need access to the private key.
  # The existing qBittorrent profile enables reverse proxy support and trusts
  # 127.0.0.1, allowing its CSRF check to use X-Forwarded-Host.
  services.nginx.virtualHosts.qbittorrent-webui = {
    serverName = domain;
    onlySSL = true;
    listen = [
      { addr = "0.0.0.0"; port = 9998; ssl = true; }
      { addr = "[::]"; port = 9998; ssl = true; }
    ];
    sslCertificate = "${certificateDirectory}/${domain}.crt";
    sslCertificateKey = "${certificateDirectory}/${domain}.key";
    extraConfig = ''
      allow 100.64.0.0/10;
      allow fd7a:115c:a1e0::/48;
      deny all;
    '';
    locations."/" = {
      proxyPass = "http://127.0.0.1:9999";
      recommendedProxySettings = false;
      extraConfig = ''
        proxy_http_version 1.1;
        proxy_set_header Host $proxy_host;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Host $http_host;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cookie_path / "/; Secure";
      '';
    };
  };
}
