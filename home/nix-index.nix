{ inputs, ... }:

{
  # Provides a prebuilt index, so `nix-index` never has to be run by hand.
  imports = [ inputs.nix-index-database.homeModules.nix-index ];

  programs.nix-index = {
    enable = true;
    enableFishIntegration = true;
  };
}
