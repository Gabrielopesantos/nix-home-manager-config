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
      plugins = import ./plugins.nix { inherit lib; };

      rule = action: effect: resource: { inherit action effect resource; };
    in
    {
      # No `skills`: OpenCode reads ~/.agents/skills (./default.nix).
      # OpenCode wrote an empty cli.json before home-manager managed it.
      xdg.configFile."opencode/cli.json".force = true;

      programs.opencode = {
        enable = true;
        package = pkgs.llm-agents.opencode;

        settings = {
          model = "claude-agent/claude-opus-5-6";
          default_agent = "build";

          # OpenCode allows everything by default, so list only what must ask.
          # Do not add a `*` allow rule: it also overrides the plan agent's edit
          # block and the .env prompt. This list is not a sandbox.
          permissions =
            map (rule "shell" "ask") [
              "sudo *"
              "rm *"
              "dd *"
              "mkfs*"
              "ssh *"
              "scp *"
              "rsync *"
              "git push *"
              "git * push *"
              "git reset --hard *"
              "git clean *"
              "gh * create *"
              "gh * merge *"
              "gh api *"
              "nixos-rebuild *"
              "home-manager *"
              "make update *"
              "systemctl *"
              "sops *"
            ]
            # OpenCode also finds these inside the plugins in ~/.claude/skills.
            ++ map (rule "skill" "deny") plugins.excludedSkills;

          # Loads its hooks and skills from the source tree around it.
          plugins = [ "${plugins.caveman}/src/plugins/opencode" ];
        };

        # Stylix sets this, but OpenCode 2 ignores it and home-manager warns.
        tui = mkForce { };

        # So select the Stylix theme here. Its `dark` colors are the active
        # palette, also in the light specialisation.
        cli.theme = {
          name = "stylix";
          mode = "dark";
        };

        context = ./AGENTS.md;
        enableMcpIntegration = true;
      };
    }
  );
}
