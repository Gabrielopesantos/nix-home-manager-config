# nix-home-manager-config

Before you say that a change is done, run the same checks as CI:

```sh
nix flake check
nix fmt -- --check $(git ls-files '*.nix')
nix build .#homeConfigurations.gabriel.activationPackage .#homeConfigurations.gabriel-headless.activationPackage --no-link
```

## Find errors quickly

Evaluate after each edit, before the full checks. This takes seconds and builds little:

```sh
nix eval --raw .#homeConfigurations.gabriel.activationPackage.drvPath
```

Look up options and packages in the locked inputs. Do not guess them:

```sh
nix eval --json .#homeConfigurations.gabriel.options.programs.<name> --apply builtins.attrNames
nix eval --raw .#homeConfigurations.gabriel.options.programs.<name>.<option>.description
nix eval --raw .#homeConfigurations.gabriel.pkgs.<pkg>.version
```

`nixpkgs#<pkg>` is the nixpkgs of the system, not the one that this flake locks.

## Notes

- The flake sees only git-tracked files. Run `git add` on a new file before you build.
- `make update` applies the configuration to the machine. Ask before you run it.
- AI tool configuration is in `home/dev/ai/`. Skills and plugins are pinned with
  npins and selected in `home/dev/ai/plugins.nix`.
- `gabriel-headless` is `gabriel` with `gui.enable = false`. Put graphical packages
  behind `config.gui.enable`.
