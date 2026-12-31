deps:

{
  haskell = import ./haskell.nix deps;
  java = import ./java.nix deps;
  llm = import ./llm.nix deps;
  lsp = import ./lsp.nix deps;
  python = import ./python.nix deps;
  rust = import ./rust.nix deps;
  scala = import ./scala.nix deps;
}
