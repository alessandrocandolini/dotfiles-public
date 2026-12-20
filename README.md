[![CI](https://github.com/alessandrocandolini/dotfiles-public/actions/workflows/nvim-tests.yml/badge.svg)](https://github.com/alessandrocandolini/dotfiles-public/actions/workflows/nvim-tests.yml)
# dotfiles

This repository contains the configuration for my laptop and the tools I use regularly. It includes:

* nix-darwin configuration based on *flakes* and *home-manager*, in `nix-darwin/`
* Neovim configuration
* Dotfiles 

Dotfiles and nvim configuration are managed using [stow](https://www.gnu.org/software/stow/) instead of nix. 
This is a deliberate choice: for now I prefer not to manage them with Nix so I can move away from Nix any time with minimal effort. 
They all live in this repository should I decide to migrate more configuration to Nix in the future.

The configuration is intended to be used on macOS as that's my primary platform (e.g., nix-darwin) although some parts (e.g. Neovim) in principle should work on Linux too.
Hereafter, the guide focuses only on macOS.

See [bashrc.md](bashrc.md), [vimrc.md](vimrc.md), and [nix.md](nix.md) for more details about specific dotfiles.

## Requirements

* `git`
* GNU `stow` 
* `make` (recommended)

On macOS, `git` and `make` are usually installed with the developer tools, although updating them via a package manager can be convenient.

Install `stow` using `nix`
```bash
nix-shell -p stow
```
or using `homebrew`
```bash
brew install stow
```
More installation options are available [here](https://www.gnu.org/software/stow/).

## Run

Clone this repo and run:
```bash
make all
```
The [makefile](Makefile) provides phony targets for individual configurations if you want more granularity:
```bash
make bash
``` 
```
make alacritty 
```
```
make nvim
```

Alternatively, invoke `stow` directly 
```bash
stow --no-folding --verbose --target ~ <name of the folder>
```

To run in dry mode, use the `--simulate` option: 
```bash
stow --simulate --no-folding --verbose --target ~ <name of the folder>
```

## Neovim packages

See the [Neovim quick guide](vimrc.md#quick-guide) for everyday commands, including spell checking.

- `make nvim-update`: update the plugin lockfile in isolation; review and commit it (locally or in CI).
- `make nvim-sync`: apply the locked revisions and build hooks after pulling, then remove obsolete plugins (preserving those in `NVIM_PACK_EXCLUDE`); failures exit nonzero and can be retried.
- `make nvim-test`: test the configuration in isolation.

Normal startup loads prepared plugins. See [requirements and usage](vimrc.md#managing-plugin-versions).

## Update the flake-based nix-darwin setup

The flake-based setup lives in `nix-darwin/`. Its host definitions in
[`flake.nix`](nix-darwin/flake.nix) specify machine-specific usernames; adjust
these before using the configuration on another machine.

From the repository root, update the lockfiles and build without activating:

```bash
make nix-update
darwin-rebuild build --flake ./nix-darwin#this-mac
```

If the build succeeds, activate the configuration:

```bash
sudo darwin-rebuild switch --flake ./nix-darwin#this-mac
```

`make nix-update` updates both the `nix-darwin` and `nvim-tests` lockfiles.

## Keep Makefile up to date

When adding a new target, remember to update the list of targets in the Makefile.
## Why --no-folding?

* For dotfiles placed directly in $HOME (e.g., `.bashrc`, `.gitconfig`), the `--no-folding` flag is redundant and can be omitted.
* For configurations that reside in nested directories where there might be other files that we don't necessarily wanna track in git (e.g., `~/.config/`), always use `--no-folding` to prevent stow from creating a symlink to the entire folder instead of linking individual files, and the content of that folder to become part of this repo.

## stow-global-ignore

By default, stow creates symbolic links for all files except those matching patterns specified in `$HOME/.stow-global-ignore`.

This repository includes a predefined `.stow-global-ignore file`, which can be installed via stow.

Note: `.gitignore` is excluded by default. If you intend to apply stow git, ensure your `.stow-global-ignore` file does not exclude gitignore. You can use the one provided in this repository.
