{
  description = "Norpie's NixOS configuration";

  inputs = {
    horizon = {
      url = "github:horizon-rust/horizon";
      inputs.nixpkgs.follows = "nixpkgs";
    };


    # Nixpkgs
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-23.11";

    # Nixpkgs unstable
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # Nixpkgs master
    # nixpkgs.url = "github:nixos/nixpkgs/master";

    # Nixpkgs local: ~/repos/nixpkgs
    # nixpkgs.url = "/home/norpie/repos/nixpkgs";

    # Nixpkgs personal
    nixpkgs.url = "github:norpie/nixpkgs/norpie";

    # Nixpkgs pr
    # nixpkgs.url = "github:mschwaig/nixpkgs/comically-bad-rocm-workaround";

    hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Norpie's suckless builds
    dwm = {
      url = "github:norpie/dwm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    st = {
      url = "github:norpie/st";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dmenu = {
      url = "github:norpie/dmenu";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Lix
    # lix-module = {
      # url = "https://git.lix.systems/lix-project/nixos-module/archive/2.93.2-1.tar.gz";
      # inputs.nixpkgs.follows = "nixpkgs";
    # };

    # Hipfire
        # hipfire.url = "github:Kaden-Schutt/hipfire";

    # Claude usage monitor and waybar module
    claude-stuff = {
      url = "github:norpie/claude-stuff";
    };

    # Hearth, the roleplay chat server; tested against its own nixpkgs pin
    hearth.url = "git+file:///home/norpie/repos/hearth";

    # media, the household media server; run as a Home Manager user service
    media = {
      url = "git+file:///home/norpie/repos/media";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # The Qwen4 inference engine; run as a Home Manager user service. It pins its own nixpkgs for ROCm.
    inference.url = "git+file:///home/norpie/repos/inference";

    # Overlays
    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Hyprland
    hyprland.url = "github:hyprwm/Hyprland";

    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins";
      inputs.hyprland.follows = "hyprland";
    };

    hyprsplit = {
      url = "github:shezdy/hyprsplit";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.hyprland.follows = "hyprland";
    };

    # Custom modules
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nixos-wsl,
    # hipfire,
    # lix-module,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    inherit (nixpkgs) lib;
    configLib = import ./lib {inherit lib;};
    specialArgs = {inherit inputs configLib nixpkgs system;};
  in {
    nixosConfigurations = {
      jupiter = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        modules = [
          (configLib.relativeToRoot "hosts/jupiter/configuration.nix")
          home-manager.nixosModules.home-manager
          # hipfire.nixosModules.default
          # lix-module.nixosModules.default
        ];
      };
      venus = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        modules = [
          (configLib.relativeToRoot "hosts/venus/configuration.nix")
          home-manager.nixosModules.home-manager
          # lix-module.nixosModules.default
        ];
      };
      mars = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        modules = [
          (configLib.relativeToRoot "hosts/mars/configuration.nix")
          home-manager.nixosModules.home-manager
          # lix-module.nixosModules.default
        ];
      };
      wsl = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        system = "x86_64-linux";
        modules = [
          (configLib.relativeToRoot "hosts/wsl/configuration.nix")
          # lix-module.nixosModules.default
        ];
      };
      vm = nixpkgs.lib.nixosSystem {
        inherit specialArgs;
        modules = [
          (configLib.relativeToRoot "hosts/vm/configuration.nix")
          home-manager.nixosModules.home-manager
          # lix-module.nixosModules.default
        ];
      };
    };

    packages.${system}.install = let
      pkgs = import nixpkgs {inherit system;};
    in
      pkgs.writeShellApplication {
        name = "install";
        runtimeInputs = with pkgs; [
          git
          jq
          rsync
          ntfs3g
          btrfs-progs
        ];
        text = ''sudo ${./install.sh} "$@"'';
      };

    apps.${system}.default = {
      type = "app";
      program = "${self.packages.${system}.install}/bin/install";
    };
  };
}
