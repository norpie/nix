{
  pkgs,
  inputs,
  ...
}: let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.system};
in {
  imports = [
    inputs.spicetify-nix.nixosModules.default
  ];

   programs.spicetify = {
     enable = true;
     enabledExtensions = with spicePkgs.extensions; [
       adblockify
       hidePodcasts
       shuffle # shuffle+ (special characters are sanitized out of extension names)
      fullAppDisplay
      shuffle
      hidePodcasts
      loopyLoop
      powerBar
      seekSong
      skipStats
      songStats
      showQueueDuration
      copyToClipboard
      savePlaylists
      playNext
      copyLyrics
      sectionMarker
      beautifulLyrics
      oneko
     ];
     theme = spicePkgs.themes.catppuccin;
     colorScheme = "mocha";
   };
  environment.systemPackages = with pkgs; [
    spotify
    ncspot
  ];
}
