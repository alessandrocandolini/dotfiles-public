{ pkgs, inputs, ... }:

{
  home.packages = [
    pkgs._1password-cli
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex
  ];
}
