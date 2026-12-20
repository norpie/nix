# Dynamically mount jupiter's samba shares (see services/nas.nix on jupiter).
#
# A small daemon keeps /mnt/{data,media,repos} pointed at the best path to
# jupiter for as long as the machine is up:
#   1. jupiter's LAN address, when port 445 answers there
#   2. jupiter's tailscale address, when that answers instead
#   3. nothing: the shares are lazily unmounted
# It re-checks every `interval` seconds (`unreachableInterval` when jupiter is
# gone) and immediately on NetworkManager events (connect/disconnect/resume),
# so nothing is decided only at boot and boot never waits for the network.
#
# Credentials are NOT in the repo. Create them once, as root:
#   install -m 600 /dev/stdin /var/lib/jupiter-mounts/credentials <<EOF
#   username=norpie
#   password=...
#   EOF
{pkgs, ...}: let
  lanAddress = "192.168.1.94";
  vpnAddress = "100.125.116.5"; # jupiter.vpn
  shares = ["data" "media" "repos"];
  mountRoot = "/mnt";
  interval = 15;
  unreachableInterval = 60;
  credentials = "/var/lib/jupiter-mounts/credentials";
  options = builtins.concatStringsSep "," [
    "credentials=${credentials}"
    "uid=1000"
    "gid=100"
    "file_mode=0755"
    "dir_mode=0755"
    "vers=3.1.1"
    "seal"
    "soft" # return errors instead of hanging when jupiter disappears
    "echo_interval=15" # notice a dead server faster than the 60s default
    "actimeo=1"
    "iocharset=utf8"
  ];

  daemon = pkgs.writeShellApplication {
    name = "jupiter-mounts";
    runtimeInputs = with pkgs; [bash coreutils util-linux cifs-utils gnused];
    text = ''
      shares=(${builtins.concatStringsSep " " shares})
      warned_creds=0
      last_route="unset"

      log() { echo "$*"; }

      reachable() {
        timeout 2 bash -c ": >/dev/tcp/$1/445" 2>/dev/null
      }

      pick_address() {
        if reachable ${lanAddress}; then
          echo ${lanAddress}
        elif reachable ${vpnAddress}; then
          echo ${vpnAddress}
        fi
      }

      # Host part of the cifs source currently mounted on $1 (empty if none).
      mounted_host() {
        { findmnt -n -t cifs -o SOURCE --mountpoint "$1" 2>/dev/null || true; } \
          | head -n1 | sed -E 's|^//([^/]+)/.*|\1|'
      }

      reconcile() {
        local want have share mp
        want=$(pick_address)
        if [[ "$want" != "$last_route" ]]; then
          log "jupiter route: ''${want:-unreachable}"
          last_route="$want"
        fi

        # Without credentials we can't mount anything, so don't touch existing
        # mounts either (unmounting would only lose a working manual mount).
        if [[ ! -r ${credentials} ]]; then
          if (( ! warned_creds )); then
            log "missing ${credentials}, leaving mounts alone (see jupiter-mounts.nix)"
            warned_creds=1
          fi
          return 0
        fi
        warned_creds=0

        for share in "''${shares[@]}"; do
          mp="${mountRoot}/$share"
          have=$(mounted_host "$mp")
          [[ "$have" == "$want" ]] && continue

          if [[ -n "$have" ]]; then
            log "$mp: unmounting //$have/$share (want: ''${want:-none})"
            umount -f -l "$mp" || log "$mp: unmount failed"
          fi

          if [[ -n "$want" ]]; then
            mkdir -p "$mp"
            if mount.cifs "//$want/$share" "$mp" -o "${options}"; then
              log "$mp: mounted //$want/$share"
            else
              log "$mp: mounting //$want/$share failed"
            fi
          fi
        done
      }

      # SIGUSR1 (sent by the NetworkManager dispatcher) cuts the sleep short.
      trap ':' USR1

      while true; do
        reconcile
        # Back off when jupiter is unreachable so an absent server doesn't cost
        # two TCP probes every 15s forever; NetworkManager events still nudge
        # immediately.
        if [[ "$last_route" == "unset" ]]; then
          sleep ${toString unreachableInterval} &
        else
          sleep ${toString interval} &
        fi
        wait $! || true
        kill $! 2>/dev/null || true
      done
    '';
  };
in {
  environment.systemPackages = [pkgs.cifs-utils];

  systemd.services.jupiter-mounts = {
    description = "Mount jupiter's shares over LAN or tailscale when reachable";
    wantedBy = ["multi-user.target"];
    after = ["network.target" "tailscaled.service"];
    serviceConfig = {
      ExecStart = "${daemon}/bin/jupiter-mounts";
      Restart = "always";
      RestartSec = "5s";
      StateDirectory = "jupiter-mounts";
      StateDirectoryMode = "0700";
    };
    # Stopping/restarting (e.g. on switch) leaves existing mounts alone; the
    # restarted daemon adopts them. systemd unmounts them at shutdown.
  };

  networking.networkmanager.dispatcherScripts = [
    {
      type = "basic";
      source = pkgs.writeShellScript "jupiter-mounts-nudge" ''
        ${pkgs.systemd}/bin/systemctl kill -s USR1 --kill-whom=main jupiter-mounts.service || true
      '';
    }
  ];
}
