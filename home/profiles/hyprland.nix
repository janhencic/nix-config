# Desktop for the NixOS hosts, which run Hyprland. The system's side of it
# is nixos/desktop.nix.
{
  imports = [
    ./headless.nix
    ../alacritty.nix
    ../desktop-apps.nix
    ../fonts.nix
    ../hyprland
  ];
}
