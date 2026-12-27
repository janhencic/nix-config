# Graphical session: Hyprland started from SDDM, with PipeWire for audio.
# The user's side of it is home/profiles/hyprland.nix.
{ pkgs, ... }:

{
  programs.hyprland.enable = true;

  services = {
    # The SDDM login screen runs on X11.
    xserver.enable = true;
    libinput.enable = true;

    displayManager = {
      sddm.enable = true;
      defaultSession = "hyprland";
    };

    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
    };
  };

  security.rtkit.enable = true;

  hardware.bluetooth.enable = true;

  environment = {
    # Makes Chromium and Electron apps run as native Wayland clients.
    sessionVariables.NIXOS_OZONE_WL = "1";

    systemPackages = [
      pkgs.pinentry-curses

      # Needed for Hyprland screen sharing.
      pkgs.unstable.pipewire
      pkgs.unstable.wireplumber
      pkgs.unstable.xdg-desktop-portal-hyprland
      pkgs.unstable.libcamera
      pkgs.unstable.xdg-desktop-portal
      pkgs.unstable.grim
      pkgs.unstable.slurp
    ];
  };
}
