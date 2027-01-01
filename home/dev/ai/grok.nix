# Grok Build. home-manager has no module for it.
{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
{
  config = mkIf config.devTools.enable (
    let
      settings = {
        mcp_servers = mapAttrs (_: server: { inherit (server) url; }) config.programs.mcp.servers;
        # A classifier reviews tool calls and asks when it does not approve one.
        ui.permission_mode = "auto";

        # By default Grok also loads the files of Claude Code and Codex. That loads
        # the skills twice and runs hooks that were written for the other tool.
        compat.claude = {
          agents = false;
          hooks = false;
          mcps = false;
          rules = false;
          skills = false;
        };
        compat.codex = {
          hooks = false;
          skills = false;
        };
      };
    in
    {
      home.packages = [ pkgs.llm-agents.grok ];

      # No skills here: Grok reads ~/.agents/skills (./default.nix).
      home.file.".grok/AGENTS.md".source = ./AGENTS.md;

      # Grok saves its /settings in config.toml; merge declared keys into a
      # writable file.
      home.activation.grokSettings = hm.dag.entryAfter [ "linkGeneration" ] (
        hm.generators.mkImpureConfigMerger {
          inherit pkgs;
          format = "toml";
          empty = "{}";
          jqOperation = "$dynamic * $static";
          path = "${config.home.homeDirectory}/.grok/config.toml";
          staticSettings = (pkgs.formats.toml { }).generate "grok-config.toml" settings;
          mode = "600";
        }
      );
    }
  );
}
