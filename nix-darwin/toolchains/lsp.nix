{ pkgs, ... }:

{
  packages = with pkgs; [
    bash-language-server
    shellcheck
    nil
    nixfmt
    lua-language-server
    ltex-ls-plus
  ];
}
