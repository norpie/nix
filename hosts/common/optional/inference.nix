{inputs, ...}: let
  models = "/home/norpie/persist/ai/text-models";
in {
  home-manager.users.norpie = {
    imports = [inputs.inference.homeManagerModules.default];
    services.inference = {
      enable = true;
      settings = {
        # No API key: anyone on the LAN and the tailnet can use it. `inference` controls it, on this machine only.
        host = "0.0.0.0";
        port = 5005;

        mmproj = "${models}/mmproj/qwen4-mmproj-BF16.gguf";
        ctx-size = 131072;
        ubatch-size = 2048;
        spec-type = "draft-mtp";
        spec-draft-n-max = 4;
        sparse-decode-from = 6144;

        top-k = 20;
        top-p = 0.95;
        min-p = 0;
        temp = 1.0;
        presence-penalty = 0;
        reasoning = "on";
        reasoning-effort = "high";

        # `inference switch NAME` changes it, and the choice outlives a restart.
        profile = "qwen";
        profiles = {
          qwen.model = "${models}/full/UD-IQ4_XS/Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00001-of-00002.gguf";
          anti-slop.model = "${models}/full/UD-IQ4_XS-antislop/Qwen4-35B-A3B-abliterated-antislop-UD-IQ4_XS-00001-of-00002.gguf";
          # Text only: the engine ignores the shared mmproj, drafting and sparse decoding settings for it.
          gemma = {
            model = "${models}/full/gemma-4-26B-A4B-qat-heretic-v2/gemma-4-26B-A4B-it-qat-q4_0-uncensored-heretic-v2-Q4_0.gguf";
            top-k = 64;
          };
        };
      };
    };
  };
}
