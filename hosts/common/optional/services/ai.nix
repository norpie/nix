{
  inputs,
  pkgs,
  ...
}: let
  hearth = inputs.hearth.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  imports = [inputs.hearth.nixosModules.default];

  environment.systemPackages = with pkgs; [
  ];

  # Hearth has no auth. The firewall is off on jupiter (core/network.nix), so this is reachable on the LAN
  # and the tailnet; keep it off any network you don't trust.
  services.hearth = {
    enable = true;
    bind = {
      address = "0.0.0.0";
      port = 8710;
    };
    # The mock stands in for the llama.cpp engine until the GPU is free; point this at the engine then.
    settings.provider.base_url = "http://127.0.0.1:8711/v1";
  };

  systemd.services.hearth-mock = {
    description = "Hearth's mock chat-completion engine";
    wantedBy = ["multi-user.target"];
    before = ["hearth.service"];
    serviceConfig = {
      ExecStart = "${hearth}/bin/hearth-mock --listen 127.0.0.1:8711";
      DynamicUser = true;
      Restart = "on-failure";
    };
  };

  # services = {
  #   ollama = {
  #     enable = false;
  #     package = pkgs.ollama-rocm;
  #     host = "0.0.0.0";
  #     home = "/home/norpie/persist/ai/ollama-state";
  #     acceleration = false;
  #   };
  #   open-webui = {
  #     enable = false;
  #     host = "0.0.0.0";
  #     port = 3000;
  #     stateDir = "/home/norpie/persist/ai/open-webui-state";
  #   };
  # };
}
