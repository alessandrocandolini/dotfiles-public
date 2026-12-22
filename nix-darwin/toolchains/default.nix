# A toolchain reads dependencies and returns packages and optional session variables.
{
  compose =
    readers: deps:
    let
      results = map (read: read deps) readers;
      mergeVariable =
        name: values:
        if builtins.all (value: value == builtins.head values) values then
          builtins.head values
        else
          throw "Conflicting toolchain values for ${name}";
    in
    {
      packages = builtins.concatMap (result: result.packages or [ ]) results;
      env = builtins.zipAttrsWith mergeVariable (map (result: result.env or { }) results);
    };

  local =
    modify: read: deps:
    read (modify deps);

  haskell = import ./haskell.nix;
  java = import ./java.nix;
  llm = import ./llm.nix;
  lsp = import ./lsp.nix;
  python = import ./python.nix;
  rust = import ./rust.nix;
  scala = import ./scala.nix;
}
