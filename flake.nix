{
  description = "Blood language playground";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/64ac961a07ffd23b52f06ae9f6e6fc84dad7906e";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      each = nixpkgs.lib.genAttrs systems;
    in {
      packages = each (system:
        let pkgs = import nixpkgs { inherit system; };
        in rec {
          blood = pkgs.callPackage ./nix/blood.nix { };
          default = blood;
        });
      devShells = each (system:
        let pkgs = import nixpkgs { inherit system; };
        in {
          default = pkgs.mkShell {
            packages = [ self.packages.${system}.blood pkgs.python3 pkgs.git ];
            BLOOD_CPU = "generic";
          };
        });
    };
}
