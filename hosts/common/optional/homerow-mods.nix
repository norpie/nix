# Homerow mods for a laptop's built-in keyboard, matching the Corne's ZMK
# config in ~/repos/keebs (config/corne/corne.keymap).
{lib, ...}: let
  mods = {
    a = "lmet";
    s = "lalt";
    d = "lsft";
    f = "lctl";
    j = "rctl";
    k = "rsft";
    l = "ralt";
    ";" = "rmet";
  };
  hrmOpts = "(same-hand ignore) (unknown-hand hold) (timeout hold) (require-prior-idle 150) (tap-repress-timeout 175)";
  hrm = key: mod: "${key} (tap-hold-opposite-hand-release 280 ${key} ${mod} ${hrmOpts})";
in {
  services.kanata = {
    enable = true;
    keyboards.internal = {
      # Lets the Waybar module (~/.local/bin/st-homerow) follow layer changes.
      port = 7070;
      # Only the built-in keyboard: the Corne already does this in firmware.
      devices = ["/dev/input/by-path/platform-i8042-serio-0-event-kbd"];
      # defchordsv2 refuses to load without concurrent-tap-hold.
      extraDefCfg = "process-unmapped-keys yes concurrent-tap-hold yes";
      # ZMK equivalents: tapping-term-ms 280, require-prior-idle-ms 150,
      # quick-tap-ms 175, balanced + hold-trigger-on-release with the opposite
      # hand and thumbs as trigger positions. Keys outside defhands (space,
      # enter, arrows, ...) stand in for the thumbs and trigger hold.
      config = ''
        (defhands
          (left  grv 1 2 3 4 5 q w e r t a s d f g z x c v b)
          (right 6 7 8 9 0 - = y u i o p [ ] \ h j k l ; ' n m , . /))

        (defalias
          ${lib.concatStringsSep "\n  " (lib.mapAttrsToList hrm mods)}
          osft (one-shot 5000 lsft)
          hrm-toggle (switch
            ((layer base)) (layer-switch plain) break
            () (layer-switch base) break))

        (defchordsv2 (home ins) @hrm-toggle 80 all-released ())

        (defsrc a s d f j k l ; 102d home ins)
        (deflayer base @a @s @d @f @j @k @l @; @osft home ins)
        (deflayer plain a s d f j k l ; @osft home ins)
      '';
    };
  };
}
