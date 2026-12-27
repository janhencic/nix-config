# What every machine gets, whatever it is used for.
{ lib, pkgs, ... }:

{
  boot = {
    loader = {
      # The default. A machine that needs a different boot loader turns this
      # off and sets up its own, the way hosts/pc does.
      systemd-boot.enable = lib.mkDefault true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_6_12;
  };

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Ljubljana";
  i18n.defaultLocale = "en_US.UTF-8";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  environment.sessionVariables = {
    XDG_CONFIG_HOME = "\${HOME}/.config";
    TERM = "xterm-256color";
  };

  programs = {
    mosh.enable = true;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
  };

  services.openssh.enable = true;
}
