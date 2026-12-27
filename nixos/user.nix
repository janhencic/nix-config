# My account, and Home Manager to set up its environment as part of the
# system. Which profile from home/profiles it gets is up to each host.
{
  config,
  inputs,
  lib,
  ...
}:

{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  users.users.janhencic = {
    isNormalUser = true;
    initialPassword = "123";
    extraGroups = [
      "wheel"
      "networkmanager"
    ]
    ++ lib.optional config.virtualisation.docker.enable "docker";
  };

  home-manager = {
    # Build the home configuration from the system's package set instead of
    # evaluating a second one.
    #
    # `useUserPackages` is left off on purpose. The per-user profile it
    # installs into only links what is in `environment.pathsToLink`, and that
    # leaves out share/fish, so fish would lose the completions packages ship.
    useGlobalPkgs = true;
    extraSpecialArgs = { inherit inputs; };
  };
}
