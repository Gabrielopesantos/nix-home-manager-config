{
  pkgs,
  config,
  lib,
  ...
}:
let
  agentTTL = 60 * 60 * 8; # 8 hours in seconds
  pinentryPkg = if config.gui.enable then pkgs.pinentry-qt else pkgs.pinentry-tty;
in
{
  options.gpg.keyId = lib.mkOption {
    type = lib.types.str;
    default = "67825262EAAF4EBE";
    description = "GPG key ID used for signing and the KEYID env var.";
  };

  config = {
    home.packages = with pkgs; [
      bitwarden-cli
      yubikey-manager
      yubikey-personalization
      pinentryPkg
      pcsc-tools # for pcsc_scan
      cryptsetup
    ];

    home.sessionVariables = {
      KEYID = config.gpg.keyId;
    };

    programs.gpg = {
      enable = true;
      publicKeys = [
        {
          source = ../keys/gabriel-pub.asc;
          trust = "ultimate"; # your own key -> ultimate, so encrypt-to-self is promptless
        }
      ];
    };

    services.gpg-agent = {
      enable = true;
      enableSshSupport = true; # THIS is what makes the A subkey act as your SSH agent
      pinentry.package = pinentryPkg;
      verbose = true;
      defaultCacheTtl = agentTTL;
      maxCacheTtl = agentTTL;
    };

    programs.ssh.matchBlocks.atlas = {
      hostname = "atlas.tailcadc07.ts.net";
      user = "gabriel";
    };
  };
}
