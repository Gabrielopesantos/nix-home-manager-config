{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
{
  imports = [
    ./claude.nix
    ./opencode.nix
  ];

  config = mkIf config.devTools.enable {
    # Read by OpenCode. Claude Code gets plugins instead (./claude.nix).
    home.file =
      mapAttrs' (name: path: nameValuePair ".agents/skills/${name}" { source = path; })
        (import ./plugins.nix { inherit lib; }).sharedSkills;

    # Shared by modules with enableMcpIntegration.
    programs.mcp = {
      enable = true;
      servers.context7.url = "https://mcp.context7.com/mcp";
    };

    home.packages = [
      # Usage tracking
      pkgs.ccusage
    ]
    # TEMPORARY: remove when https://github.com/NixOS/nixpkgs/pull/603519 arrives
    ++ optional config.gui.enable (
      pkgs.callPackage "${
        builtins.fetchTarball {
          url = "https://github.com/NixOS/nixpkgs/archive/fc2797372a7028ad01b7976eaa5a1bcd5f9e9b8f.tar.gz";
          sha256 = "sha256-HDwJs+lT5KsmvYT3JuWg+A0UmiFYxb2OxJkAVUDSrfc=";
        }
      }/pkgs/by-name/co/code-cursor/package.nix" { }
    );
  };
}
