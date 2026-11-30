{...}: {
  # The tokens are written by hand (see services/ntfy.nix for where they come from); after the first switch on
  # a machine, `claude-notify install` registers the hooks and the MCP server.
  home-manager.users.norpie.services.claude-notify = {
    enable = true;
    server = "https://jupiter.tail9cc75d.ts.net:2587";
    phone = "cepheus";
    tokenFile = "/home/norpie/.config/claude-notify/token";
    replyTokenFile = "/home/norpie/.config/claude-notify/reply-token";
  };
}
