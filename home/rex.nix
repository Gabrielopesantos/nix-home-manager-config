{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Personal Rex server as a systemd user service. A switch does not restart a
  # running server, because that ends every session. To use a new version, run
  # `systemctl --user restart rex`.
  # Run `loginctl enable-linger` once to keep sessions after logout.
  services.rex.enable = true;

  # home-manager does not manage ~/.ssh/config here (programs.ssh is off).
  programs.rex.sshGuard = false;

  # Key bindings. To apply a change without a restart, run `rex config reload`.
  xdg.configFile."rex/init.lua".source = ./rex.lua;

  # Unofficial client: Rex has no official Linux app.
  home.packages = lib.optional config.gui.enable pkgs.rex-rune;
}
