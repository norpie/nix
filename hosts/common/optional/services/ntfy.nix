{...}: let
  domain = "jupiter.tail9cc75d.ts.net";
  port = 2587;
  certificateDirectory = "/var/lib/vaultwarden-tls";
in {
  # Push notifications for claude-notify (github:norpie/claude-stuff). Users, their access and their tokens
  # come from the environment file, written by hand and kept out of the store:
  #   NTFY_AUTH_USERS=phone:<bcrypt from `ntfy user hash`>:admin,replier:<bcrypt>:user
  #   NTFY_AUTH_ACCESS=replier:claude-reply-*:wo
  #   NTFY_AUTH_TOKENS=phone:<`ntfy token generate`>:claude,replier:<`ntfy token generate`>:buttons
  # The replier token rides in every question's buttons, so it may only write replies.
  services.ntfy-sh = {
    enable = true;
    environmentFile = "/ntfy-sh.env";
    settings = {
      base-url = "https://${domain}:${toString port}";
      behind-proxy = true;
      auth-default-access = "deny-all";
      cache-duration = "12h";
    };
  };

  # TLS with the Tailscale certificate renewed by vaultwarden.nix, reachable from the tailnet only, as
  # qbittorrent.nix does.
  services.nginx.virtualHosts.ntfy = {
    serverName = domain;
    onlySSL = true;
    listen = [
      { addr = "0.0.0.0"; inherit port; ssl = true; }
      { addr = "[::]"; inherit port; ssl = true; }
    ];
    sslCertificate = "${certificateDirectory}/${domain}.crt";
    sslCertificateKey = "${certificateDirectory}/${domain}.key";
    extraConfig = ''
      allow 100.64.0.0/10;
      allow fd7a:115c:a1e0::/48;
      deny all;
    '';
    locations."/" = {
      proxyPass = "http://[::1]:2586";
      proxyWebsockets = true;
      extraConfig = ''
        proxy_buffering off;
        proxy_request_buffering off;
        proxy_read_timeout 3m;
        proxy_send_timeout 3m;
      '';
    };
  };
}
