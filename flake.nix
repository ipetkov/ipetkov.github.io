{
  description = "My personal blog";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }:
    let
      supportedSystems = [
        "x86_64-linux"
      ];

      eachSystem =
        systems: f:
        let
          # Merge together the outputs for all systems.
          op =
            attrs: system:
            let
              ret = f system;
              op =
                attrs: key:
                attrs
                // {
                  ${key} = (attrs.${key} or { }) // {
                    ${system} = ret.${key};
                  };
                };
            in
            builtins.foldl' op attrs (builtins.attrNames ret);
        in
        builtins.foldl' op { } systems;
    in
    eachSystem supportedSystems (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        myPkgs = {
          blog = pkgs.callPackage ./blog.nix { };
        };
      in
      {
        checks = myPkgs;
        packages = myPkgs // {
          default = myPkgs.blog;
        };

        devShells = {
          default = pkgs.mkShell {
            inputsFrom = builtins.attrValues self.checks.${system};

            buildInputs = [
              pkgs.exiftool
              pkgs.graphviz
              pkgs.nixpkgs-fmt
            ];
          };

          ci = pkgs.mkShell {
            packages = [
              pkgs.rsync
            ];
          };

          zizmor = pkgs.mkShell {
            packages = [
              pkgs.zizmor
            ];
          };
        };
      }
    );
}
