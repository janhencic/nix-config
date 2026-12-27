{ pkgs, ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;

    # Monitors differ per machine, so each host sets
    # `wayland.windowManager.hyprland.settings.monitor` itself.
    extraConfig = ''
      # This is my Hyprland config, refer to the wiki for more information
      # https://wiki.hyprland.org/Configuring/Configuring-Hyprland/

      ${builtins.readFile ./look_and_feel.conf}

      ${builtins.readFile ./keybindings.conf}
      ${builtins.readFile ./input.conf}
      ${builtins.readFile ./env_vars.conf}
    '';
  };

  # The launcher that keybindings.conf starts.
  home.packages = [ pkgs.rofi ];
}
