{
  inputs,
  lib,
  ...
}: {
  options.flake.lib = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = {};
  };

  config.flake.lib = let
    mkPkgs = system:
      import inputs.nixpkgs {
        inherit system;
        overlays = [
          inputs.nix4vscode.overlays.forVscode
          inputs.firefox-addons.overlays.default
          (_: prev: {
            # https://github.com/NixOS/nixpkgs/issues/513245
            openldap = prev.openldap.overrideAttrs {
              doCheck = !prev.stdenv.hostPlatform.isi686;
            };
            multiverse = inputs.multiverse.lib.mkMultiverse {
              system = prev.stdenv.hostPlatform.system;
              config = prev.config;
            };
          })
        ];
        config = {
          allowUnfree = true;
          allowInsecurePredicate = pkg:
            builtins.elem (lib.getName pkg) [
              # insecure dependencies of zotero
              "firefox-esr-140-bin-unwrapped"
            ];
          android_sdk.accept_license = true;
        };
      };
  in {
    mkHost = system: name: let
      pkgs = mkPkgs system;
      specialArgs = {
        inherit inputs;
        inherit system;
        hostname = name;
      };
    in {
      ${name} = inputs.nixpkgs.lib.nixosSystem {
        inherit pkgs;
        inherit specialArgs;
        modules = [
          # Keep the list order to inject the special args
          inputs.home-manager.nixosModules.home-manager
          {home-manager.extraSpecialArgs = specialArgs;}
          inputs.self.modules.nixos.${name}
        ];
      };
    };

    mkHome = system: name: let
      pkgs = mkPkgs system;
      extraSpecialArgs = {
        inherit inputs;
        inherit system;
        username = name;
      };
    in {
      ${name} = inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        inherit extraSpecialArgs;
        modules = [inputs.self.modules.homeManager.${name}];
      };
    };

    mirror = {
      # https://nixos-cn.org/tutorials/installation/Networking.html
      nix = [
        "https://mirrors.cernet.edu.cn/nix-channels/store"
        "https://mirror.sjtu.edu.cn/nix-channels/store"
      ];
      pypi = "https://pypi.tuna.tsinghua.edu.cn/simple";
    };
  };
}
