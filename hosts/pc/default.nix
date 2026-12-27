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

  networking.hostName = "pc";

  home-manager.users.janhencic = {
    imports = [ ../../home/profiles/hyprland.nix ];

    # See https://wiki.hyprland.org/Configuring/Monitors/
    wayland.windowManager.hyprland.settings.monitor = [
      "DP-3,5120x2160@165,auto,1.33,bitdepth,10"
      "DP-4,5120x2160@165,auto,1.33,bitdepth,10"
    ];
  };

  # GRUB instead of systemd-boot, to have Windows in the boot menu. On this
  # disk Windows keeps its boot manager on an EFI partition of its own, and
  # systemd-boot only offers what is on the partition it started from. GRUB
  # searches every partition for it.
  boot.loader = {
    systemd-boot.enable = false;
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      extraEntries = ''
        menuentry "Windows Boot Manager" {
          insmod part_gpt
          insmod fat
          search --no-floppy --file --set=root /EFI/Microsoft/Boot/bootmgfw.efi
          chainloader /EFI/Microsoft/Boot/bootmgfw.efi
        }
      '';
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.05"; # Did you read the comment?
}
