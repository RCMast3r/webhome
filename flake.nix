{
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };
  outputs = inputs@{self, flake-parts, nixpkgs, ...}:
    let
      webhome-overlays = [
        (final: prev: {
          pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
            (python-final: python-prev: {
              webhome-py = python-final.callPackage ./py { };
            })
            # https://nixos.org/manual/nixpkgs/stable/#mkpythoneditablepackage-function
            # TODO: 
            # (python-final: python-prev: {
            #   mutable-webhome-py = python-final.mkPythonEditablePackage { }
            # })
          ];
        })
      ];


    in 
      flake-parts.lib.mkFlake { inherit inputs; } 
      {
        flake.overlays = {
          default = nixpkgs.lib.composeManyExtensions webhome-overlays;
        };
        imports = [
          # TODO turn this on
          inputs.treefmt-nix.flakeModule
        ];
        systems = [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ];

        perSystem = {config, pkgs, system, ...}:
        {
          _module.args.pkgs = import inputs.nixpkgs {
              inherit system;
              overlays = [ self.overlays.default ];
          };
          packages.test = pkgs.python312Packages.webhome-py;
        };
      };
}