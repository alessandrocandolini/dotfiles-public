deps:

let
  inherit (deps) pkgs;
  tools = import ./toolchains deps;
in
{
  java = pkgs.mkShell {
    inherit (tools.java) packages env;
  };

  scala = pkgs.mkShell {
    packages = tools.java.packages ++ tools.scala.packages;
    inherit (tools.java) env;
  };

  haskell = pkgs.mkShell {
    inherit (tools.haskell) packages;
  };

  rust = pkgs.mkShell {
    inherit (tools.rust) packages;
  };

  lsp = pkgs.mkShell {
    inherit (tools.lsp) packages;
  };

  python = pkgs.mkShell {
    inherit (tools.python) packages;
  };

  llm = pkgs.mkShell {
    packages = tools.llm.packages ++ [
      deps.llmAgents.codex
      deps.llmAgents.claude-code
    ];
  };
}
