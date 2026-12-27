{
  description = "NixOS and Home Manager configuration for my machines";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tvbeat-ssh = {
      url = "github:tvbeat/tvbeat-ssh";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;

      # Everything in here is built from one package set: nixpkgs with these
      # settings, extended by overlay.nix.
      nixpkgsArgs = {
        config.allowUnfree = true;
        overlays = [ self.overlays.default ];
      };

      # Platforms the packages, dev shell and checks are provided for. A host
      # names its own platform in its hardware-configuration.nix.
      systems = [ "x86_64-linux" ];
      pkgsFor = lib.genAttrs systems (system: import nixpkgs (nixpkgsArgs // { inherit system; }));
      forAllSystems = f: lib.genAttrs systems (system: f pkgsFor.${system});

      # A whole machine, described by hosts/<name>.
      mkHost =
        name:
        lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/${name}
            { nixpkgs = nixpkgsArgs; }
          ];
        };

      # Only the user environment, for a machine that somebody else manages.
      # On the hosts above the system configuration sets this up instead.
      mkHome =
        {
          profile,
          system ? "x86_64-linux",
          username ? "janhencic",
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsFor.${system};
          extraSpecialArgs = { inherit inputs; };
          modules = [
            profile
            {
              home = {
                inherit username;
                homeDirectory = "/home/${username}";
              };
              programs.home-manager.enable = true;
            }
          ];
        };
    in
    {
      # sudo nixos-rebuild switch --flake .#pc    (or .#laptop)
      nixosConfigurations = lib.genAttrs [ "laptop" "pc" ] mkHost;

      # home-manager switch --flake .
      homeConfigurations = {
        janhencic = mkHome { profile = ./home/profiles/headless.nix; };
      };

      overlays.default = import ./overlay.nix inputs;

      # The packages from pkgs/, for `nix run` and `nix build`.
      packages = forAllSystems (pkgs: pkgs.local);

      # Tools for working on this repository. Also the way in on a machine
      # that has nothing but Nix: `nix develop`, then `home-manager switch`.
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          NIX_CONFIG = "extra-experimental-features = nix-command flakes";
          packages = [
            pkgs.git
            home-manager.packages.${pkgs.stdenv.hostPlatform.system}.default
            pkgs.unstable.nixd
            pkgs.nixfmt
            pkgs.statix
            pkgs.deadnix
            pkgs.stylua
          ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);

      # `nix flake check` evaluates both hosts by itself. These add the style
      # rules and the home configurations.
      checks = forAllSystems (
        pkgs:
        let
          # nixos-generate-config writes these, so they are not held to the
          # lint rules.
          generated = "hardware-configuration.nix";

          homes = lib.filterAttrs (
            _: home: home.pkgs.stdenv.hostPlatform.system == pkgs.stdenv.hostPlatform.system
          ) self.homeConfigurations;
        in
        {
          formatting = pkgs.runCommand "check-formatting" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
            find ${self} -name '*.nix' -exec nixfmt --check {} +
            touch $out
          '';

          lint =
            pkgs.runCommand "check-lint"
              {
                nativeBuildInputs = [
                  pkgs.statix
                  pkgs.deadnix
                ];
              }
              ''
                cd ${self}
                statix check --ignore '${generated}' -- .
                deadnix --fail --exclude $(find . -name '${generated}') -- .
                touch $out
              '';
        }
        // lib.mapAttrs' (name: home: lib.nameValuePair "home-${name}" home.activationPackage) homes
      );
    };
}
