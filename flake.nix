{
  description = "My Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Keeps its own nixpkgs: another one misses the rex-rune binary cache.
    rex-rune.url = "github:shuv1337/rex-rune/v0.25.1";
    # AI tools, updated daily. Keeps its own nixpkgs, for its binary cache.
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      stylix,
      nix-index-database,
      rex,
      rex-rune,
      llm-agents,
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
        let
          unstable = import nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
        in
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [
            (_: _: {
              rex-rune = rex-rune.packages.${system}.default;
              llm-agents = llm-agents.packages.${system};
              inherit (unstable)
                gh
                k9s
                nushell
                zed-editor
                ;
            })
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
            npins
          ];
        };
      });

      formatter = forAllSystems (system: (pkgsFor system).nixfmt);
    };
}
