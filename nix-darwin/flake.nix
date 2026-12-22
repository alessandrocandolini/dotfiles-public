{
  description = "nix-darwin + home-manager config";

  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-fast.url = "github:NixOS/nixpkgs/nixos-unstable";

    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs-fast";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };

    agentop = {
      url = "github:leboiko/claude-codex-pid-inspector/master";
      flake = false;
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      darwin,
      home-manager,
      ...
    }:
    let
      system = "aarch64-darwin";

      dependenciesFor = pkgs: {
        inherit pkgs;
        fast = inputs.nixpkgs-fast.legacyPackages.${pkgs.stdenv.hostPlatform.system};
        jdk = pkgs.jdk25;
        rustPkgs = pkgs.extend inputs.rust-overlay.overlays.default;
        llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
        agentopSrc = inputs.agentop;
      };

      mkMac =
        {
          username,
          certificatePath,
          host,
          allowedUnfreePackages ? [ ],
        }:
        darwin.lib.darwinSystem {
          inherit system;
          specialArgs = {
            inherit
              username
              certificatePath
              dependenciesFor
              ;
          };
          modules = [
            ./darwin-configuration.nix
            home-manager.darwinModules.home-manager
            host
            {
              nixpkgs.config.allowUnfreePredicate =
                pkg: builtins.elem (nixpkgs.lib.getName pkg) allowedUnfreePackages;

              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.${username} = {
                home.username = username;
                home.homeDirectory = "/Users/${username}";
                _module.args = { inherit inputs; };
              };
            }
          ];
        };
    in
    {
      devShells = nixpkgs.lib.genAttrs [ system "x86_64-linux" ] (
        platform: import ./shells.nix (dependenciesFor nixpkgs.legacyPackages.${platform})
      );

      darwinConfigurations.this-mac = mkMac {
        username = "alessandrocandolini";
        certificatePath = "/nix/var/nix/profiles/default/etc/ssl/certs/ca-bundle.crt";
        host = ./hosts/this-mac.nix;
        allowedUnfreePackages = [ "1password-cli" ];
      };

      darwinConfigurations.alternative-mac = mkMac {
        username = "acandolini";
        certificatePath = "/etc/nix/ca-bundle.pem";
        host = ./hosts/alternative-mac.nix;
      };
    };
}
