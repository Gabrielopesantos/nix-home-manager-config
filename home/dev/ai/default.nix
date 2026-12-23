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
    ./codex.nix
    ./opencode.nix
  ];

  config = mkIf config.devTools.enable {
    # Read by Codex and OpenCode. Claude Code gets plugins instead (./claude.nix).
    home.file =
      mapAttrs' (name: path: nameValuePair ".agents/skills/${name}" { source = path; })
        (import ./plugins.nix { inherit lib; }).sharedSkills;

    # Shared by modules with enableMcpIntegration.
    programs.mcp = {
      enable = true;
      servers.context7.url = "https://mcp.context7.com/mcp";
    };

    home.packages = with pkgs; [
      code-cursor

      # Usage tracking
      ccusage
    ];
  };
}
