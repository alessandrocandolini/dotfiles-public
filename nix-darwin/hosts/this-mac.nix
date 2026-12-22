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
    imports = [
      (home (deps // { llmClients = [ deps.llmAgents.codex ]; }))
    ];

    home.packages = [ pkgs._1password-cli ];
  };
}
