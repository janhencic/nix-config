{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../nixos/base.nix
    ../../nixos/desktop.nix
    ../../nixos/docker.nix
    ../../nixos/nvidia.nix
    ../../nixos/user.nix
    ../../nixos/zsa-keyboard.nix
  ];

  networking.hostName = "laptop";

  home-manager.users.janhencic = {
    imports = [ ../../home/profiles/hyprland.nix ];

    # See https://wiki.hyprland.org/Configuring/Monitors/
    wayland.windowManager.hyprland.settings.monitor = [
      "eDP-1,2560x1600@240,auto,1.6,bitdepth,10"
    ];
  };

  # Hybrid graphics: the NVIDIA card renders, the Intel one drives the
  # display. The bus IDs are from `lspci`, listed under 3D or VGA.
  hardware.nvidia.prime = {
    sync.enable = true;
    intelBusId = "PCI:0:2:0";
    nvidiaBusId = "PCI:1:0:0";
  };

  programs.nix-ld = {
    enable = true;
    libraries = [ pkgs.glibc ];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.05"; # Did you read the comment?
}
