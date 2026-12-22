{
  pkgs,
  username,
  certificatePath,
  dependenciesFor,
  ...
}:

let
  deps = dependenciesFor pkgs;
  home = import ../home.nix;
in
{
  nixpkgs.overlays = [ (import ../java-certificate-overlay.nix { inherit certificatePath; }) ];

  system.build = {
    javaTruststore = import ../java-truststore.nix { inherit pkgs certificatePath; };
    javaTruststoreTests = import ../tests/java-truststore.nix { inherit pkgs; };
    jdkWithCertificatesTests = import ../tests/jdk-with-certificates.nix { inherit pkgs; };
  };

  home-manager.users.${username} = {
    imports = [
      (home (
        deps
        // {
          jdk = pkgs.mkJdkWithCertificates deps.jdk;
          llmClients = [ deps.llmAgents.claude-code ];
        }
      ))
    ];

    home.packages = with pkgs; [
      kubectl
      k9s
      spacectl
      argo-rollouts
      kubectx
      aws-iam-authenticator
      amazon-ecr-credential-helper
      docker-credential-helpers
    ];
  };
}
