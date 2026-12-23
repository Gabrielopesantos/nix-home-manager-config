# nix-home-manager-config

Before you say that a change is done, run the same checks as CI:

```sh
nix flake check
nix fmt -- --check $(git ls-files '*.nix')
nix build .#homeConfigurations.gabriel.activationPackage .#homeConfigurations.gabriel-headless.activationPackage --no-link
```

- The flake sees only git-tracked files. Run `git add` on a new file before you build.
- `make update` applies the configuration to the machine. Ask before you run it.
- AI tool configuration is in `home/dev/ai/`. Skills and plugins are pinned with
  npins and selected in `home/dev/ai/plugins.nix`.
