# AGENTS.md

## Repo shape

- This repository contains personal laptop and developer-environment configuration, including macOS/Nix setup, Neovim, and shell/tool dotfiles.
- Dotfiles are managed with GNU `stow`. Treat that as the default model unless a directory clearly uses a different mechanism.
- The main user-facing entrypoints are `make all`, individual `make <target>` stow targets, `make nvim-update`, `make nvim-sync`, `make nvim-test`, and `make nix-update`.

## Stow conventions

- Top-level folders such as `nvim`, `gitconfig`, `alacritty`, `bash`, `tmux`, `starship`, and `codex` are stow packages.
- Use `stow --no-folding --target ~ <package>` semantics consistently. The `Makefile` is configured this way, and this should not change. If invoking `stow` directly, always pass `--no-folding`.
- The repo intentionally avoids folding nested config directories into one symlink. Managed files should be linked as individual leaf symlinks inside real local directories, so runtime-owned directories can keep untracked state next to the managed files. For example, `codex/.codex/config.toml` should become `~/.codex/config.toml`, while `~/.codex/` itself remains a real local directory that can contain Codex-owned files such as `auth.json`, logs, caches, skills, and other runtime state outside this repo.
- When adding a new top-level stow package, update `TASKS` in `Makefile`.

## Nix layout

- Keep user-facing nix-darwin setup and update instructions in the root `README.md`; update that guide instead of creating a duplicate guide under `nix-darwin/`.
- The macOS Nix setup lives in `nix-darwin/`, using flakes and Home Manager, with inputs pinned in `nix-darwin/flake.lock`.
- Nix CLI settings belong in `nix.settings` in `nix-darwin/darwin-configuration.nix`, which generates `/etc/nix/nix.conf` and enables `nix-command` and `flakes`.
- `nix-darwin/` is not a stow package; activate it using `darwin-rebuild switch --flake ./nix-darwin#<host>`.
- For `llm-agents` pin updates intended to update Codex, do not rely on commit dates, PR titles, or "latest main" alone. Before recommending or running a rebuild, verify the pinned source's packaged Codex version directly, for example by reading `packages/codex/hashes.json` from the candidate `llm-agents.nix` revision and confirming `version` is the expected Codex version.

## Nix toolchains

- Give each toolchain its own `nix-darwin/toolchains/<name>.nix` file and import it explicitly in `toolchains/default.nix`. Each Reader declares the dependencies it uses and returns `packages` and optional `env`. `compose` combines Readers and rejects conflicting session variables. `local` scopes a dependency change to one Reader.
- `nix-darwin/home.nix` selects the toolchains installed on both Macs. `nix-darwin/shells.nix` exposes shells independently. To keep a toolchain shell-only, leave it out of `development` in `home.nix` and retain its shell.
- `dependenciesFor` in `nix-darwin/flake.nix` supplies the pinned packages. Hosts select their LLM clients and only `alternative-mac` decorates the JDK. JVM tools consume the same `jdk` dependency. The Java Reader installs it and exports `JAVA_HOME`.
- `lsp` groups Bash, Nix, Lua and LaTeX tooling. Python stays shell-only with Basedpyright and Ruff.
- Use `nix develop ./nix-darwin#<name>` for `java`, `scala`, `haskell`, `rust`, `lsp`, `python` or `llm`. To test untracked files without staging, use `nix develop --ignore-environment "path:$PWD/nix-darwin#<name>"`.

## Neovim

- The real config lives in `nvim/.config/nvim`.
- Plugin versions are locked in `nvim/.config/nvim/nvim-pack-lock.json`. Treat lockfile changes as intentional.
- `make nvim-update` resolves plugin revisions into the lockfile in isolation; `make nvim-sync` applies locked revisions and build hooks. Startup only validates and loads prepared plugins; it does not install or update them. The CLI entrypoint is `scripts/nvim-pack.lua`, backed by `lua/config/vimpack.lua`.
- Nix installs the Scala Metals LSP server from `fast.metals` in `nix-darwin/toolchains/scala.nix` with the host's JDK 25. `nvim/.config/nvim/lua/config/metals.lua` sets `cfg.settings.useGlobalExecutable = true`, so nvim-metals uses the `metals` on PATH and never downloads its own. To update Metals, update the `nixpkgs-fast` input in `nix-darwin/flake.lock` and run `darwin-rebuild switch`. Do not use `:MetalsUpdate`.
- Neovim tests live in `nvim-tests/` and are part of the normal maintenance path for this repo.
- `make nvim-test` is the canonical test command. It enters `./nvim-tests#default` and then runs the internal test suite.
- The test shell isolates `HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`, and `XDG_CACHE_HOME`. `XDG_CONFIG_HOME` deliberately points to the repo’s `nvim/.config`, so tests load the real config while keeping plugin installs and runtime state outside the repo.
- The full test command runs package-management tests using temporary Git repositories and then syncs plugins. It performs Git writes even though the test environment is isolated; account for any active restrictions on Git operations.
- Editor tests exclude Cornelis. The test shell supplies its own external tools, including Metals and Scalafmt; packages in `nix-darwin/home.nix` are not automatically available in CI.
- If you change Neovim startup, plugin bootstrapping, or test harness paths, keep `nvim-tests/init_test.lua` and `nvim-tests/flake.nix` in sync.

## CI

- Neovim CI is defined in `.github/workflows/nvim-tests.yml`.
- Changes under `nvim/**`, `nvim-tests/**`, `scripts/nvim-pack.lua`, the Neovim workflow, or `Makefile` should be assumed to affect CI.

## Codex-specific notes

- Prefer focused changes. This repo often contains personal environment choices that are intentional even when they look unusual.
