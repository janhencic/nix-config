function nd
  if test (count $argv) -eq 0
    nix develop -c fish
  else
    nix develop $argv -c fish
  end
end
