# The terminal environment: everything that also works over SSH. Complete on
# its own for a server, and the base of the other profiles.
{
  imports = [
    ../bash.nix
    ../fish
    ../fzf.nix
    ../git.nix
    ../neovim.nix
    ../nix-index.nix
    ../shell-tools.nix
    ../tmux
  ];

  home.stateVersion = "22.11";
}
