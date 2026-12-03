{
  pkgs,
  configLib,
  inputs,
  ...
}: {
  programs.nix-ld = {
    enable = true;
  };
  imports = [
    inputs.nixos-wsl.nixosModules.wsl

    (configLib.relativeToRoot "hosts/common/core/dev.nix")
    (configLib.relativeToRoot "hosts/common/core/nix.nix")
    (configLib.relativeToRoot "hosts/common/core/packages.nix")
    (configLib.relativeToRoot "hosts/common/core/shell.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/ssh.nix")
    (configLib.relativeToRoot "hosts/common/optional/services/zerotierone.nix")
    (configLib.relativeToRoot "hosts/common/optional/remote-building-client.nix")
  ];

  time = {
      timeZone = "Europe/Brussels";
      hardwareClockInLocalTime = true;
  };

  wsl.enable = true;
  wsl.defaultUser = "norpie";
  users.users.norpie.openssh.authorizedKeys.keys = [
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA1HZYpb3n9b0AHB6ZpM0QaXJrQSRjpT0wxXR2U3tRpYkHqE3wXjgPRtuMuLvp8Zv4WZ4c8tTmq1CH8hCIGTeQNIWfrEDNyjmRcitrQMPtoulsRKQUAwWI5isib5afW8SscNga7Br6mqX5xRwqmcL/c1DS+RZfwPYlDQaO+wxsQEx2KL9SuwCumckC1ii4o8tCGPs4EE1nrSZUZRcSbljd5IXLCYSTJQG0dHqTpYMMqqYZfKFcaSZSr8cF+CRX9Q4yORIcjOVQYONKh0jaFP7TAznP5Rz8wKZqzOsaVUT4AwjL22zMu5uEfibCyaFibRGI0zO5cfDJ1EGUItiDGWQjtAtlLhPq4vBXiEARBmOQcmuEaF0R9kPeD84LoOTyfoXtPD6EX+6j44l8CdYYWppGEDmyJr+co1WAfc2/d0gp9fU0XGp+xmljSWmxNuTjY6+L+b1MZ7YrtDch6vEtzGWLMIsNsr6zKu1cHeia8zo37kWRRDrn5gt/TxubsPb6Jm/rS4czwuddi+VTDQWDHgtfGBr3198evahCCIzQhwC+yMCdhx7xEQom9VT7HekxiT+G3DBet8DdaX1BquLcS5wuP6WfL7rONbTC4EKVtiGyEYJZSPPJtY1sRoi0GaMKy26i/fZL688poxfbQXgTTbyVLv35uf3yCkZtRpr65pZQkj8PkfXOFjCzNwA2Y0BpIHy8lq0d9gFJHvATkHptgtl5AepU5NwDBe2UPz5Vq69uWmSgwuBV0XOuCSe9j7NhYkK8/Adtgq2A5yf73XfqzBMSEOkwlnfM2W3e2FS6ICG6s2lHjxbsr2ZfDTe4ngtm5kd5GgP1+kKdhAd5pvNm9dH2Z7l4emGeh9Bk0k0mRW2xe/dNUGJPqyK8DplJP4qoVnf5N4jSU5PJ7TILW2NrEgKOagzV+Kp5E0D6CLM85UQCucvmRnjqgLkeKJpA0BEjW36DYwSDAIak2RrjcV5f9WsTwwzaDXW5J1huPqhAEjrGUyfes81o5TOkqhatTRyrVDPsiugMC/TjzW8SK1pmPzakVUFIlzrSaefk9OWu4kkzOLzD1Sr7wjgEn616EUQoEwGxJeJoMiSYjPoRC0SAHZR0dKa9HWSkw9DS1NYry1+d/3eBfMKSoP3jWP6S4S6GyNHI+47uyUD5kNad/1tTWFmkxTJWcaTtH5KNCN3jkO6yxOSCGr8xV68efRbFNfr5T51YG4Z80hqEVw4XlC6BhCE9l+5STAp3I36fmQGU0awvyIPQatnFmBmnLS6NF6Jbikq41EDJ1U2FjFzlSgZd+0fvTzSpFL7loKm/eJB5Wvue1be3E5ByTDC80OpP8JNpzEmx/QdyzgER4xqzJ/Q8U8MvYGWgKAJtFYUNVWgFoNyYsrhe/NPXZBDodt6By2zx0jXaaIaTsMbVj9PLi4cU69Ugdo5ouy4XZmrmxncogSUbmLN7gh1ytvdwdWl4urYoPs21u0P6S6oaVrx7S+CvMVQdPY4VY3CXoS0+QOttR41AneKS5x83BIM/qCUKTxDgRACakc1nAALc1+f2Nx9NyPYEcl63oDeX0RSDwXzNbMgSFjVAiXRbwxKC8JslZgAt0mQOnkGaSH42y1f04crIUPLYsijNDXwaerDEgVt5gyi8vye9Jbk4E6t6XyToqyMed5rhD3eR1A37z5rME25O+ELFNOUF7j8t3phSlbsjHtnzWe0j8m7dBXdFPXdl69yUCzbM4MjzLO5+EnJiXPwvPH0J/oWE0N+NQWOuHI/kEmFCHxtgONI5vfTcgDdoIccRVVps"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICYMKJo0UVB8Pl0ZfQAe9XLwhHSKfaCzP4ylZQqqFnGG"
  ];


  wsl.wslConf.network.hostname = "wsl";
  wsl.useWindowsDriver = true;
  wsl.docker-desktop.enable = true;

  environment.sessionVariables.LD_LIBRARY_PATH = [ "/run/opengl-driver/lib" ];

  environment.systemPackages = with pkgs; [
    xclip
  ];

  system.stateVersion = "24.05";
}
