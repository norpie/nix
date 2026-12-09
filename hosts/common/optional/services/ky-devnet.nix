{
  lib,
  pkgs,
  ...
}: let
  # K/Y Group's development sites under *.ky.test, for jupiter, the LAN and the tailnet. The CA is made once by
  # /home/norpie/repos/dc/ky-group/ky-dev/devnet/make-ca.sh; its key stays in caDirectory, root-only.
  stateDirectory = "/var/lib/ky-devnet";
  caDirectory = "${stateDirectory}/ca";
  tlsDirectory = "${stateDirectory}/tls";

  # The public CA certificate, copied here after make-ca.sh has run. Until it is committed, only DNS runs.
  caCertificate = ./ky-devnet-ca.crt;
  haveCa = builtins.pathExists caCertificate;

  interfaces = ["eno1" "tailscale0"];
  names = lib.attrNames sites;

  issueCertificate = pkgs.writeShellApplication {
    name = "ky-devnet-issue-certificate";
    runtimeInputs = [pkgs.openssl pkgs.coreutils pkgs.systemd];
    text = ''
      certificate=${tlsDirectory}/cert.pem
      key=${tlsDirectory}/key.pem
      if [ ! -f ${caDirectory}/ca.key ]; then
        echo "ky-devnet: no CA in ${caDirectory}; run ky-dev's devnet/make-ca.sh" >&2
        exit 1
      fi
      if openssl x509 -checkend 2592000 -noout -in "$certificate" >/dev/null 2>&1; then
        exit 0
      fi

      install -d -m 0750 -o root -g nginx ${tlsDirectory}
      work=$(mktemp -d)
      trap 'rm -rf "$work"' EXIT
      cat > "$work/extensions" <<EOF
      basicConstraints = critical, CA:FALSE
      keyUsage = critical, digitalSignature
      extendedKeyUsage = serverAuth
      subjectAltName = DNS:ky.test, DNS:*.ky.test
      EOF
      openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
        -subj /CN=ky.test -keyout "$work/key.pem" -out "$work/request.pem"
      # 397 days is the longest validity Apple platforms accept for a server certificate.
      openssl x509 -req -in "$work/request.pem" -days 397 \
        -CA ${stateDirectory}/ca.crt -CAkey ${caDirectory}/ca.key \
        -extfile "$work/extensions" -out "$work/cert.pem"
      install -m 0640 -o root -g nginx "$work/key.pem" "$key.new"
      install -m 0640 -o root -g nginx "$work/cert.pem" "$certificate.new"
      mv "$key.new" "$key"
      mv "$certificate.new" "$certificate"
      echo "ky-devnet: issued $certificate"

      if [ "''${1:-}" != --no-reload ]; then
        systemctl try-reload-or-restart --no-block nginx.service
      fi
    '';
  };

  backend = port: {
    proxyPass = "http://127.0.0.1:${toString port}";
    proxyWebsockets = true;
    recommendedProxySettings = true;
  };
  # The trailing slash makes nginx strip the location's /api/ prefix.
  api = port: backend port // {proxyPass = "http://127.0.0.1:${toString port}/";};
  # Vite rejects a Host outside its server.allowedHosts, so the dev servers get their own address as Host.
  viteServer = port: {
    proxyPass = "http://127.0.0.1:${toString port}";
    proxyWebsockets = true;
    extraConfig = ''
      proxy_set_header Host $proxy_host;
      proxy_set_header X-Forwarded-Host $host;
      proxy_set_header X-Forwarded-Proto $scheme;
      proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    '';
  };
  sites = {
    auth = {"/" = backend 8800;};
    assets = {
      "/api/" = api 8810;
      "/" = viteServer 5174;
    };
    bi = {
      "/api/" = api 8790;
      "/" = viteServer 5173;
    };
    components = {"/" = viteServer 5175;};
    exchange = {
      "/api/" = api 8830;
      "/" = viteServer 5176;
    };
    legal = {
      "/api/" = api 8840;
      "/" = viteServer 5177;
    };
  };
in {
  config = lib.mkMerge [
    {
      # Answers only *.ky.test, each query with the address of the interface it came in on; anything else is refused.
      services.dnsmasq = {
        enable = true;
        resolveLocalQueries = false;
        settings = {
          interface = interfaces;
          except-interface = "lo";
          # bind-dynamic rather than bind-interfaces: tailscale0 can appear after dnsmasq starts, and libvirt's
          # dnsmasq keeps 192.168.122.1:53.
          bind-dynamic = true;
          no-resolv = true;
          no-hosts = true;
          local = "/ky.test/";
          localise-queries = true;
          interface-name = lib.concatMap (name: map (interface: "${name}.ky.test,${interface}/4") interfaces) names;
        };
      };

      # The firewall is off on jupiter (core/network.nix); these hold if it is turned on. 443 is opened by vaultwarden.nix.
      networking.firewall.interfaces = lib.genAttrs interfaces (_: {
        allowedTCPPorts = [53];
        allowedUDPPorts = [53];
      });
    }

    (lib.mkIf haveCa {
      security.pki.certificateFiles = [caCertificate];

      environment.systemPackages = [issueCertificate];

      # Issues the first certificate before nginx is reloaded with the new sites; renewal is the timer's.
      system.activationScripts.ky-devnet-certificate = {
        deps = ["users" "groups"];
        text = ''
          if [ ! -f ${tlsDirectory}/cert.pem ]; then
            ${lib.getExe issueCertificate} --no-reload || echo "ky-devnet: no certificate issued" >&2
          fi
        '';
      };

      systemd.services.ky-devnet-certificate = {
        description = "Renew the *.ky.test certificate";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = lib.getExe issueCertificate;
        };
      };
      systemd.timers.ky-devnet-certificate = {
        wantedBy = ["timers.target"];
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "1h";
        };
      };

      services.nginx = {
        enable = true;
        # Keys sort after vaultwarden.nix's host, which stays the first server and so the default on 80 and 443.
        virtualHosts = lib.mapAttrs' (name: locations:
          lib.nameValuePair "ky-devnet-${name}" {
            serverName = "${name}.ky.test";
            forceSSL = true;
            sslCertificate = "${tlsDirectory}/cert.pem";
            sslCertificateKey = "${tlsDirectory}/key.pem";
            inherit locations;
          })
        sites;
      };
    })
  ];
}
