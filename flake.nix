{
  description = "nix-darwin and home-manager configuration for my Macs";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # fenix = {
    #   url = "github:nix-community/fenix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-stable,
      darwin,
      home-manager,
      # fenix,
      self,
    }@inputs:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};

      darwinSystem = darwin.lib.darwinSystem {
        inherit inputs system;
        modules = [
          home-manager.darwinModules.home-manager
          ./configuration.nix
        ];
      };
    in
    {
      # One entry per machine hostname (`hostname -s`)
      darwinConfigurations."mbp-de-ludovic" = darwinSystem;
      darwinConfigurations."MacBook-Pro-de-Ludovic" = darwinSystem;

      formatter.${system} = pkgs.nixfmt;

      checks.${system}.formatting = pkgs.runCommand "check-formatting" { } ''
        ${pkgs.lib.getExe pkgs.nixfmt} --check ${self}
        touch $out
      '';
    };
}
