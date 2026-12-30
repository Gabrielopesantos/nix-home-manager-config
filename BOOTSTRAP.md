# Bootstrap

Steps to set up on a fresh machine.

## 1. Install Nix (non-NixOS only)

Determinate Systems installer - enables flakes by default:

```sh
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Restart shell or source the Nix profile after install.

## 2. Clone config

```sh
git clone <repo-url> ~/nix-home-manager-config
```

Use this path: the Claude Code status line links to a script in it.

## 3. First switch

```sh
cd ~/nix-home-manager-config
nix run home-manager -- switch --flake .#gabriel
```

Subsequent switches: `make update`
Headless machines (no GUI): `make headless`, which selects `.#gabriel-headless`.
For the first headless switch, use `nix run home-manager -- switch --flake .#gabriel-headless`.

If you use `NPINS_OVERRIDE_*` environment variables for local plugin sources,
run `home-manager switch --impure --flake .#gabriel` explicitly.

## 4. Set fish as default shell (non-NixOS only)

Home Manager installs fish but can't write `/etc/shells` on non-NixOS:

```sh
echo $HOME/.nix-profile/bin/fish | sudo tee -a /etc/shells
chsh -s $HOME/.nix-profile/bin/fish
```

Log out and back in for the change to take effect.

## NixOS

On NixOS, home-manager can be used standalone (same steps above) or as a NixOS module. With standalone, set `programs.fish.enable = true` in the NixOS configuration: that adds fish to `/etc/shells`.
