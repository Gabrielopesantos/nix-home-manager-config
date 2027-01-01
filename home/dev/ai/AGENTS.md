# Global instructions

- The machine is managed with Nix and home-manager. Do not install tools globally
  with pip, npm -g, cargo install or curl scripts. Use a missing tool once with
  `nix run nixpkgs#<pkg> -- <args>` or `nix shell nixpkgs#<pkg>`.
- Prefer a project's own dev shell (`nix develop`, `flake.nix`, `shell.nix`) when
  one exists.
- Prefer ASD-STE100 Simplified Technical English (STE). Use ASCII art to explain
  flows and diagrams whenever possible.
- Start scripts with `#!/usr/bin/env bash`. NixOS has no `/bin/bash`.
- `sudo` needs a password and you have no terminal to type it. Give me the command
  to run.
- Limit large output: search first, then read only the lines that you need.
