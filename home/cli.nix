{ pkgs, ... }:
{
  programs.bat.enable = true;

  home.packages = with pkgs; [
    # TEMPORARY: remove when https://github.com/NixOS/nixpkgs/pull/607650 arrives
    (devenv.override {
      nixVersions = pkgs.nixVersions // {
        nixComponents_git = pkgs.nixVersions.nixComponents_git.overrideScope (
          _: _: { inherit (pkgs) libgit2; }
        );
      };
    })
    dust
    fastfetch
    fd
    jq
    jless
    yq
    glow
    gnumake
    ncdu
    rclone
    ripgrep
    sd
    pass
    tldr
    tokei
    tree

    man-pages
    man-pages-posix
    file
    zip
    unzip
    lsof

    # Nix
    nh # home-manager/nixos-rebuild wrapper; shows a package diff before switching
    nix-diff # explains why two derivations differ, input by input
    nix-output-monitor # `nom build` - readable, structured build output
    nix-tree # interactive browser of a package's dependency closure
    nvd # diffs package versions between two generations
  ];

  # comma (`, cowsay hi` - run a package once without installing it)
  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;
}
