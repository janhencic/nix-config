# Nix config

My NixOS and Home Manager configuration, as one flake.

| Output | What it is | How to apply it |
| --- | --- | --- |
| `nixosConfigurations.pc`, `.laptop` | A whole machine, user environment included | `sudo nixos-rebuild switch --flake .#pc` |
| `homeConfigurations.janhencic` | Only the terminal environment, for a server somebody else manages | `home-manager switch --flake .` |
| `packages.neovim` | Neovim with my configuration built in | `nix run .#neovim` |

## Layout

```
flake.nix        which hosts and profiles exist, and the package set they share
overlay.nix      what is added to nixpkgs: pkgs.unstable and pkgs.local
hosts/<name>/    one machine: its hardware, and the modules and profile it uses
nixos/           system modules for hosts to pick from
home/            Home Manager modules, one per program
home/profiles/   what a user environment is made of
pkgs/            packages built here; pkgs/neovim also holds the editor's Lua configuration
```

## How it fits together

- **One package set.** `nixpkgsArgs` in `flake.nix` defines it once: the stable
  release, unfree packages allowed, plus `overlay.nix`. Hosts, their home
  environment and the standalone home configurations all build from it, so a
  module only ever asks for `pkgs`. Newer versions come from `pkgs.unstable.<name>`.
- **A host is a list of choices.** `hosts/<name>/default.nix` imports the modules
  from `nixos/` it wants and names a profile from `home/profiles/`. Anything that
  is true for one machine only (GPU pairing, monitors, a boot loader other than
  the default) is set there, including Home Manager options under
  `home-manager.users.janhencic`.
- **Profiles build on each other.** `headless.nix` is the terminal environment and
  works on its own. `hyprland.nix` adds the desktop to it. The modules in
  `home/` say nothing about who or where they are for, so the same profile works
  inside a NixOS host and standalone.

## Common tasks

**Add a program.** Terminal tools go in `home/shell-tools.nix`, graphical ones in
`home/desktop-apps.nix`. Each entry says where it comes from: `pkgs.<name>` for the
stable release, `pkgs.unstable.<name>` for the newest version. A program that needs
configuring gets its own file in `home/`, imported from the profile it belongs to.

**Add a fish function.** Save it as `home/fish/functions/<name>.fish`, one function
per file. Every file in that directory ends up in `~/.config/fish/functions`.

**Look up an option.** In Neovim, hover over an option (`<leader>lv`) for its type
and description, or jump to the module that declares it (`<leader>ld`). Resting the
cursor on a name shows what it is: highlighted means there is a definition to jump
to, underlined means it is only the attribute set that options sit in. This is
`nixd` reading the options and packages of this flake, which the editor
configuration expects at `~/nix-config`.

**Add a machine.** Create `hosts/<name>/` with the generated
`hardware-configuration.nix` and a `default.nix` modelled on an existing one, then
add the name to `nixosConfigurations` in `flake.nix`.

**Set up a server.** With nothing but Nix installed:

```sh
nix --extra-experimental-features 'nix-command flakes' develop
home-manager switch --flake .
```

This applies `homeConfigurations.janhencic`. To give one machine its own profile,
add an entry named `janhencic@<hostname>`, which `home-manager` prefers on that
machine. `mkHome` takes `profile`, `username` and `system`.

**Update.** `nix flake update`, then `nix flake check`, then rebuild.

**Before committing.** `nix fmt` formats the Nix files. `nix flake check` evaluates
both hosts, builds the home configurations, and fails on unformatted files and on
`statix` or `deadnix` findings. Nix only sees files Git knows about, so `git add`
new files first.
