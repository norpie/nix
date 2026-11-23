{pkgs, ...}: {
  services.fstrim.enable = true;
  services.upower.enable = true;
  services.smartd.enable = true;
  environment.systemPackages = with pkgs; [
    smartmontools
  ];
}
