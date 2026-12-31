{
  pkgs,
  username,
  dependenciesFor,
  ...
}:

let
  deps = dependenciesFor pkgs;
  home = import ../home.nix;
in
{
  home-manager.users.${username} = {
    imports = [ (home deps) ];

    home.packages = [
      deps.llmAgents.codex
      pkgs._1password-cli
    ];
  };
}
