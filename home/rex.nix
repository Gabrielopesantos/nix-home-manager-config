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

  # Sessions inherit the service environment. Start after the graphical session,
  # so that they have DISPLAY and WAYLAND_DISPLAY (pinentry-qt needs them).
  # TODO: address remote use (for example, from a phone) before you need it:
  # - after a reboot, Rex does not run until someone logs in on the desktop;
  # - GPG prompts open on the desktop, not on the remote device.
  # Possible fix: set the two variables on this service, and add a pinentry
  # wrapper that uses a text prompt when PINENTRY_USER_DATA=tty.
  systemd.user.services.rex = lib.mkIf config.gui.enable {
    Unit.After = [ "graphical-session.target" ];
    Install.WantedBy = lib.mkForce [ "graphical-session.target" ];
  };

  # home-manager does not manage ~/.ssh/config here (programs.ssh is off).
  programs.rex.sshGuard = false;

  # Key bindings. To apply a change without a restart, run `rex config reload`.
  xdg.configFile."rex/init.lua".source = ./rex.lua;

  # Unofficial client: Rex has no official Linux app.
  home.packages = lib.optional config.gui.enable pkgs.rex-rune;
}
