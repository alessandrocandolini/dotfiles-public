{
  rustPkgs,
  agentopSrc,
  llmAgents,
  llmClients,
  ...
}:

let
  agentop = rustPkgs.rustPlatform.buildRustPackage {
    pname = "agentop";
    version = "unstable";
    src = agentopSrc;
    cargoLock.lockFile = agentopSrc + "/Cargo.lock";
    cargoTestFlags = [
      "--lib"
      "--bins"
    ];
  };
in
{
  inherit agentop;
  packages = [
    llmAgents.ccusage
    agentop
  ]
  ++ llmClients;
}
