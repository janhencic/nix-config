{
  programs.fish.enable = true;

  # ~/.config/fish/functions is where fish looks for a function it has not
  # loaded yet: the first time <name> is called, it reads <name>.fish from
  # there. Every file in ./functions is linked into that directory.
  #
  # The source directory is called `functions` as well, for fish-lsp: it
  # treats a file directly inside any directory of that name as one fish loads
  # on demand, and does not report the function named after it as unused.
  #
  # `recursive` links each file on its own, not the directory as a whole, so
  # that `programs.fish.functions` and other modules can still add files.
  xdg.configFile."fish/functions" = {
    source = ./functions;
    recursive = true;
  };
}
