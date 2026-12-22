{ pkgs, rustPkgs, ... }:

let
  rustToolchain = rustPkgs.rust-bin.stable."1.100.0".default.override {
    extensions = [
      "rust-analyzer"
      "rust-src"
      "clippy"
      "rustfmt"
      "llvm-tools-preview"
    ];
  };
in
{
  inherit rustToolchain;

  packages = [
    rustToolchain
    pkgs.cargo-generate
    pkgs.cargo-expand
    pkgs.just
  ];
}
