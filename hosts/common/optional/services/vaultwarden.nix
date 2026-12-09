{ config, lib, pkgs, ... }:
let
    domain = "jupiter.tail9cc75d.ts.net";
    certificateDirectory = "/var/lib/vaultwarden-tls";
in {
    services.vaultwarden = {
        enable = true;
        backupDir = "/mnt/data/data/vaultwarden";
        environmentFile = "/var/lib/vaultwarden/vaultwarden.env";
        config = {
            DOMAIN = "https://${domain}";
            SIGNUPS_ALLOWED = false;

            ROCKET_ADDRESS = "127.0.0.1";
            ROCKET_PORT = 8222;
            ROCKET_LOG = "critical";
        };
    };

    # The upstream module also runs the backup at every boot, ordered before
    # vaultwarden; with backupDir on a spinning disk that held graphical.target
    # back ~45s. The daily timer (Persistent) still covers it.
    systemd.services.backup-vaultwarden.wantedBy = lib.mkForce [ ];

    # Store the certificate outside Tailscale's private state directory so
    # tailscaled can safely restore its state directory to mode 0700.
    systemd.services.tailscale-cert-vaultwarden = {
        description = "Request Tailscale certificate for Vaultwarden";
        wants = [ "tailscaled.service" ];
        after = [ "tailscaled.service" ];
        serviceConfig = {
            Type = "oneshot";
            User = "root";
            Group = "nginx";
            StateDirectory = "vaultwarden-tls";
            StateDirectoryMode = "0750";
            UMask = "0027";
        };
        script = ''
            certificate=${certificateDirectory}/${domain}.crt
            key=${certificateDirectory}/${domain}.key

            rm -f "$certificate.tmp" "$key.tmp"
            ${pkgs.tailscale}/bin/tailscale cert \
                --min-validity=720h \
                --cert-file="$certificate.tmp" \
                --key-file="$key.tmp" \
                ${domain}
            chmod 0640 "$certificate.tmp" "$key.tmp"
            mv "$certificate.tmp" "$certificate"
            mv "$key.tmp" "$key"

            ${pkgs.systemd}/bin/systemctl try-reload-or-restart --no-block nginx.service
        '';
    };

    systemd.timers.tailscale-cert-vaultwarden = {
        description = "Renew the Vaultwarden Tailscale certificate";
        wantedBy = [ "timers.target" ];
        timerConfig = {
            OnCalendar = "daily";
            Persistent = true;
            RandomizedDelaySec = "1h";
        };
    };

    systemd.services.nginx = {
        wants = [ "tailscale-cert-vaultwarden.service" ];
        after = [ "tailscale-cert-vaultwarden.service" ];
    };

    services.nginx = {
        enable = true;
        # Records which key exchange group each client negotiates, to check
        # that every client offers X25519MLKEM768 before requiring it.
        commonHttpConfig = ''
            log_format tls '$time_iso8601 $remote_addr $ssl_protocol $ssl_curve '
                           '"$request" $status "$http_user_agent"';
            access_log /var/log/nginx/access.log tls;
        '';
        virtualHosts.${domain} = {
            enableACME = false;
            forceSSL = true;
            sslCertificate = "${certificateDirectory}/${domain}.crt";
            sslCertificateKey = "${certificateDirectory}/${domain}.key";
            locations."/" = {
                proxyPass = "http://127.0.0.1:${toString config.services.vaultwarden.config.ROCKET_PORT}";
                proxyWebsockets = true;
            };
        };
    };

    networking.firewall.allowedTCPPorts = [ 443 ];
}
