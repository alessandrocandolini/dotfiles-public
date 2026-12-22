deps:
{
  lib,
  inputs,
  ...
}:

let
  inherit (deps) pkgs;
  toolchains = import ./toolchains;

  development =
    with toolchains;
    compose [
      java
      scala
      haskell
      rust
      lsp
      llm
    ];
  tools = development deps;

  cli = with pkgs; [
    jq
    fzf
    ripgrep
    fd
    git
    gh
    delta
    awscli2
    unzip
    pigz # multicore gz
    curl
    tmux
    starship
    coreutils
    zlib
    pkg-config
    universal-ctags
    # aerc
    proximity-sort
    tree
    nerd-fonts.meslo-lg
    eza
    docker_29
    docker-compose
    colima
    mactop
  ];

  nvim = [ inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default ];

in
{
  home.stateVersion = "25.05";

  home.packages = cli ++ nvim ++ tools.packages;

  programs.bash.enable = false;
  home.file.".git-completion.bash".source = "${pkgs.git}/share/bash-completion/completions/git";
  home.sessionVariables = tools.env // {
    PKG_CONFIG_PATH = "${
      lib.makeSearchPathOutput "dev" "share/pkgconfig" [ pkgs.zlib ]
    }:$PKG_CONFIG_PATH";
    CPATH = "${lib.makeSearchPathOutput "dev" "include" [ pkgs.zlib ]}:$CPATH";
    LIBRARY_PATH = "${lib.makeLibraryPath [ pkgs.zlib ]}:$LIBRARY_PATH";
  };
}
