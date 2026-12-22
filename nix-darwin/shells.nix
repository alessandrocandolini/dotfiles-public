deps:

let
  toolchains = import ./toolchains;
  mkShell =
    reader:
    let
      tools = reader deps;
    in
    deps.pkgs.mkShell {
      inherit (tools) packages;
      env = tools.env or { };
    };
in
builtins.mapAttrs (_: mkShell) {
  inherit (toolchains)
    java
    haskell
    rust
    lsp
    python
    ;
  scala = toolchains.compose [
    toolchains.java
    toolchains.scala
  ];
  llm = toolchains.local (
    d:
    d
    // {
      llmClients = [
        d.llmAgents.codex
        d.llmAgents.claude-code
      ];
    }
  ) toolchains.llm;
}
