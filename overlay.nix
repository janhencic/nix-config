# What this flake adds to nixpkgs. Every configuration uses it, see
# `nixpkgsArgs` in flake.nix.
inputs: final: prev: {
  # A second, newer package set for the things worth having the latest
  # version of: `pkgs.unstable.<name>`.
  unstable = import inputs.nixpkgs-unstable {
    inherit (final.stdenv.hostPlatform) system;

    # Only this one setting is carried over. Handing over all of
    # `final.config` would also force the defaults of the stable release onto
    # unstable, and whatever then differs from what the binary cache holds
    # gets compiled locally.
    config.allowUnfree = final.config.allowUnfree;
  };

  # Packages defined in this repository: `pkgs.local.<name>`.
  local = {
    neovim = final.unstable.callPackage ./pkgs/neovim/package.nix { };
  };

  # Taken out of the upstream overlay by name. Evaluation is lazy, so the
  # input, a private repository, is fetched only for configurations that
  # install the package.
  inherit (inputs.tvbeat-ssh.overlays.default final prev) tvbeat-ssh;
}
