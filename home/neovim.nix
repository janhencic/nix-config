{ pkgs, ... }:

{
  home = {
    # Built in pkgs/neovim, configuration included.
    packages = [ pkgs.local.neovim ];
    sessionVariables.EDITOR = "nvim";
  };
}
