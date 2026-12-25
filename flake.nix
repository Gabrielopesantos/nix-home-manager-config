{
  description = "My Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    grok-bot.url = "github:jordangarrison/grok-bot-flake";
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Keeps its own nixpkgs: another one misses the rex-rune binary cache.
    rex-rune.url = "github:shuv1337/rex-rune/v0.23.1";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      stylix,
      grok-bot,
      nix-index-database,
      rex,
      rex-rune,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      lib = nixpkgs.lib;
      forAllSystems = lib.genAttrs systems;
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [
            grok-bot.overlays.default
            (_: _: { rex-rune = rex-rune.packages.${system}.default; })
          ];
        };
    in
    {
      homeConfigurations =
        let
          mkHomeConfig =
            { host, system }:
            home-manager.lib.homeManagerConfiguration {
              pkgs = pkgsFor system;
              modules = [
                nix-index-database.homeModules.nix-index
                stylix.homeModules.stylix
                rex.homeModules.default
                ./home
                ./hosts/${host}.nix
              ];
            };
        in
        {
          "gabriel" = mkHomeConfig {
            host = "casper";
            system = "x86_64-linux";
          };
          "gabriel-headless" = self.homeConfigurations.gabriel.extendModules {
            modules = [ { gui.enable = lib.mkForce false; } ];
          };
        };

      devShells = forAllSystems (system: {
        default = (pkgsFor system).mkShell {
          packages = with (pkgsFor system); [
            git-crypt
            npins
          ];
        };
      });

      formatter = forAllSystems (system: (pkgsFor system).nixfmt);
    };
}
