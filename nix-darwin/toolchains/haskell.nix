{ pkgs, ... }:

let
  inherit (pkgs) lib;

  # GHC 9.12.4 panics in lookupIdSubst when profiling ghcide's Core.Shake.
  # Its dependants need the same setting. Revisit when moving to GHC 9.12.5.
  hlsGhc9124 = pkgs.haskell.packages.ghc9124.override {
    overrides = _: prev: {
      ghcide = pkgs.haskell.lib.disableLibraryProfiling prev.ghcide;
      hls-test-utils = pkgs.haskell.lib.disableLibraryProfiling prev.hls-test-utils;
      haskell-language-server = pkgs.haskell.lib.disableLibraryProfiling prev.haskell-language-server;
    };
  };

  hls = pkgs.haskell-language-server.override {
    haskell = pkgs.haskell // {
      packages = pkgs.haskell.packages // {
        ghc9124 = hlsGhc9124;
      };
    };
    supportedGhcVersions = [
      "9124"
      "9103"
    ];
  };
in
{
  inherit hls;

  packages = with pkgs; [
    pkgs.haskell.compiler.ghc9124
    (lib.lowPrio pkgs.haskell.compiler.ghc9103)
    stack
    cabal-install
    hls
    haskellPackages.eventlog2html.bin
    haskellPackages.fast-tags
    (haskellPackages.hoogleWithPackages (p: [
      p.adjunctions
      p.aeson
      p.algebraic-graphs
      p.ansi-terminal
      p.array
      p.base
      p.bytestring
      p.comonad
      p.containers
      p.data-fix
      p.distributive
      p.either
      p.envparse
      p.hashable
      p.megaparsec
      p.mtl
      p.optparse-applicative
      p.parser-combinators
      p.recursion-schemes
      p.req
      p.safe
      p.split
      p.tardis
      p.text
      p.unordered-containers
      p.vector
      p.witherable
    ]))
  ];
}
