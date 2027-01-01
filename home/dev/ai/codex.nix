{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
{
  config = mkIf config.devTools.enable {
    programs.codex = {
      enable = true;
      package = pkgs.llm-agents.codex;

      # Codex saves project trust and the /model choice in config.toml; merge
      # declared keys into a writable file. `model` is not declared, so it persists.
      mutableSettings = true;
      settings = {
        approval_policy = "on-request";
        # A reviewer agent decides on requests to leave the sandbox.
        approvals_reviewer = "auto_review";
        sandbox_mode = "workspace-write";
        sandbox_workspace_write.network_access = false;
        model_reasoning_effort = "high";
        file_opener = "none";
        tui.status_line = [
          "model-with-reasoning"
          "git-branch"
          "context-used"
          "five-hour-limit"
        ];
      };

      # No `skills`: Codex reads ~/.agents/skills (./default.nix).
      context = ./AGENTS.md;
      enableMcpIntegration = true;
    };
  };
}
