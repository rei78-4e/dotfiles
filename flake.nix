{
  description = "dotfiles: NixOS + flakes + Home Manager";

  inputs = {
    # GraalVM 25.6 は静的ライブラリのシンボルマニフェスト (*.a.symbols) を要求するが、
    # nixos-unstable (a349d4b) の buildGraalvm は生成しないため babashka がビルドできない。
    # 修正済み rev に一時固定。unstable に修正が入ったら nixos-unstable に戻す。
    nixpkgs.url = "github:NixOS/nixpkgs/6d57cd7c390736b607dd1f33c30d4eae94edd86a";

    nix-hazkey = {
      url = "github:aster-void/nix-hazkey/4f791a241963f6804420d69613c25c6d25610e73";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    herdr = {
      url = "github:ogulcancelik/herdr/v0.9.5";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wlmstr = {
      url = "github:rei78-4e/wlmstr/babashka";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zathura-gui = {
      url = "github:Uliboooo/zathura_thin_gui_wrapper";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri-float-sticky = {
      url = "github:probeldev/niri-float-sticky";
    };

    niri-scratchpad = {
      url = "github:argosnothing/niri-scratchpad-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri-window-hooks = {
      url = "github:rei78-4e/niri-window-hooks";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    denki-yoho = {
      url = "github:rei78-4e/denki-yoho";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:charmbracelet/nur";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helix-git = {
      url = "github:helix-editor/helix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # no nixpkgs.follows: evil-helix pins its own nixpkgs/rust-overlay
    evil-helix.url = "github:usagi-flow/evil-helix";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      linuxSystem = "x86_64-linux";
      userNames = {
        desktop = "rei";
        thinkpad = "rei";
        standalone = "rei";
      };

      gitSigningKeys = {
        desktop = "B89051A56543D9A9781C02CFCC8659005EEB10EA";
        thinkpad = "B89051A56543D9A9781C02CFCC8659005EEB10EA";
      };

      mkGitSigningConfig = signingKey: {
        xdg.configFile."git-signing.conf".text = ''
          [user]
            signingkey = ${signingKey}
        '';
      };

      mkPkgs =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

      mkHome =
        system: signingKey: userName:
        home-manager.lib.homeManagerConfiguration {
          pkgs = mkPkgs system;
          modules = [
            ./home/rei.nix
            (mkGitSigningConfig signingKey)
          ];
          extraSpecialArgs = {
            inherit inputs userName;
            standalone = true;
          };
        };
    in
    {
      devShells.${linuxSystem}.default =
        let
          pkgs = mkPkgs linuxSystem;
        in
        pkgs.mkShell {
          packages = with pkgs; [
            lua-language-server
            tombi
            biome
            nixfmt
            stylua
            shfmt
            ruby
          ];
          shellHook = ''
            export GEM_HOME="$PWD/.gem"
            export PATH="$GEM_HOME/bin:$PATH"
          '';
        };

      # ===== Home Manager (standalone) =====
      homeConfigurations = {
        ${userNames.standalone} = mkHome linuxSystem gitSigningKeys.desktop userNames.standalone;
        "${userNames.standalone}@${linuxSystem}" =
          mkHome linuxSystem gitSigningKeys.desktop
            userNames.standalone;
      };

      lib = {
        userName = userNames.standalone;
        inherit userNames;
      };

      # ===== NixOS (desktop) =====
      nixosConfigurations.thinkpad = nixpkgs.lib.nixosSystem {
        system = linuxSystem;
        specialArgs = {
          inherit inputs;
          userName = userNames.thinkpad;
        };
        modules = [
          ./hosts/thinkpad/configuration.nix

          (
            {
              pkgs,
              ...
            }:
            {
              environment.systemPackages = with pkgs; [
                bash
              ];
              environment.pathsToLink = [ "/bin" ];
            }
          )

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "bak-hm";
            home-manager.extraSpecialArgs = {
              inherit inputs;
              userName = userNames.thinkpad;
              standalone = false;
            };
            home-manager.sharedModules = [ (mkGitSigningConfig gitSigningKeys.thinkpad) ];
            home-manager.users.${userNames.thinkpad} = import ./home/rei.nix;
          }
        ];
      };

      nixosConfigurations.desktop = nixpkgs.lib.nixosSystem {
        system = linuxSystem;
        specialArgs = {
          inherit inputs;
          userName = userNames.desktop;
        };
        modules = [
          ./hosts/desktop/configuration.nix

          (
            {
              pkgs,
              ...
            }:
            {
              environment.systemPackages = with pkgs; [
                bash
              ];
              environment.pathsToLink = [ "/bin" ];
            }
          )

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "bak-hm";
            home-manager.extraSpecialArgs = {
              inherit inputs;
              userName = userNames.desktop;
              standalone = false;
            };
            home-manager.sharedModules = [ (mkGitSigningConfig gitSigningKeys.desktop) ];
            home-manager.users.${userNames.desktop} = import ./home/rei.nix;
          }

        ];
      };
    };
}
