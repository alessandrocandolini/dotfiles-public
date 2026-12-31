{ jdk, ... }:

{
  packages = [ jdk ];
  env.JAVA_HOME = "${jdk}/";
}
