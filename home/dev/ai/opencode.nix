{
  config,
  lib,
  ...
}:
with lib;
{
  config = mkIf config.devTools.enable (
    let
      plugins = import ./plugins.nix { inherit lib; };

      rule = action: effect: resource: { inherit action effect resource; };
    in
    {
      # No `skills`: OpenCode reads ~/.agents/skills (./default.nix).
      programs.opencode = {
        enable = true;

        settings = {
          model = "xai/grok-4.6";
          default_agent = "plan";

          # OpenCode allows everything by default. The last matching rule wins.
          permissions = [
            (rule "shell" "ask" "*")
          ]
          ++ map (rule "shell" "allow") [
            "git status *"
            "git diff *"
            "git log *"
            "ls *"
          ]
          # OpenCode also finds these inside the plugins in ~/.claude/skills.
          ++ map (rule "skill" "deny") plugins.excludedSkills;

          # Loads its hooks and skills from the source tree around it.
          plugins = [ "${plugins.caveman}/src/plugins/opencode" ];
        };

        # Stylix sets this, but OpenCode 2 ignores it and home-manager warns.
        tui = mkForce { };

        context = ./AGENTS.md;
        enableMcpIntegration = true;
      };
    }
  );
}
