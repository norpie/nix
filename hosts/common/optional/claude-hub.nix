{...}: {
  # Clients (the phone app) reach the hub over TLS on the LAN and the tailnet. The firewall is off in
  # core/network.nix today; this keeps the port open if it is turned on.
  networking.firewall.allowedTCPPorts = [47810];
  # The addresses (LAN, then Tailscale name and IP) are detected; `claude-hub pair` shows the QR code.
  home-manager.users.norpie.services.claude-hub = {
    enable = true;
    # Clients browse, make folders in and start sessions under these.
    roots = ["~/repos"];
  };
  # The terminal board of every session across the paired hubs (`claude-tui pair`, then `claude-tui`).
  home-manager.users.norpie.programs.claude-tui.enable = true;
}
