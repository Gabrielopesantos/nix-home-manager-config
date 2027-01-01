# The Amp coding agent. Not `programs.amp`: that is a text editor.
{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
{
  config = mkIf config.devTools.enable {
    home.packages = [ pkgs.llm-agents.amp ];

    xdg.configFile = {
      "amp/AGENTS.md".source = ./AGENTS.md;
      "amp/settings.json".source = (pkgs.formats.json { }).generate "amp-settings.json" {
        "amp.updates.mode" = "disabled";
        "amp.mcpServers" = mapAttrs (_: server: { inherit (server) url; }) config.programs.mcp.servers;
        # Amp reads ~/.agents/skills (./default.nix). Without this it also finds the
        # copies inside the plugins in ~/.claude/skills.
        "amp.skills.disableClaudeCodeSkills" = true;
      };
    };
  };
}
