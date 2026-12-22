{
  pkgs,
  fast,
  jdk,
  ...
}:

let
  sbt = pkgs.sbt.override { jre = jdk; };

  # Intentionally track newer Metals releases via the pinned unstable input.
  metals = fast.metals.override {
    jre = jdk;
    extraJavaOpts = "-XX:+UseG1GC -XX:+UseStringDeduplication -Xss4m -Xms512m";
  };

  scalafmt = pkgs.scalafmt.override { jre = jdk; };
  giter8 = pkgs.giter8.override { jre = jdk; };
in
{
  inherit
    sbt
    metals
    scalafmt
    giter8
    ;

  packages = [
    sbt
    metals
    scalafmt
    giter8
    pkgs.async-profiler
  ];
}
