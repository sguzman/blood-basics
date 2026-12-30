{
  description = "Blood language playground";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/64ac961a07ffd23b52f06ae9f6e6fc84dad7906e";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      each = nixpkgs.lib.genAttrs systems;
      pins = import ./.tack;
      examples = {
        hello = { dir = ./examples/01_hello; expected = "hello, world"; };
        gcd = { dir = ./examples/02_gcd; expected = "6"; };
        vectors = { dir = ./examples/03_vectors; expected = "-1"; };
        failures = { dir = ./examples/04_failures; expected = "150"; };
      };
      perSystem = system:
        let
          pkgs = import nixpkgs { inherit system; };
          tools = import pins.toolpkgs { inherit system; };
          blood = pkgs.callPackage ./nix/blood.nix { };
          lib = pkgs.lib;
          packaged = lib.mapAttrs (name: example:
            pkgs.stdenv.mkDerivation {
              pname = "blood-${name}";
              version = "0.1.0";
              dontUnpack = true;
              dontConfigure = true;
              dontStrip = true;
              nativeBuildInputs = [ blood ];
              BLOOD_CPU = "generic";
              buildPhase = ''
                runHook preBuild
                export HOME="$TMPDIR/home"
                mkdir -p "$HOME" "$out/bin"
                cp -R ${example.dir} source
                chmod -R u+w source
                cd source
                blood build ${name}.main --dev --symbols -o "$out/bin/${name}"
                runHook postBuild
              '';
              installPhase = "true";
              meta.mainProgram = name;
            }) examples;
          checks = lib.mapAttrs (name: example:
            pkgs.runCommand "check-blood-${name}" {
              nativeBuildInputs = [ blood ];
              BLOOD_CPU = "generic";
            } ''
              export HOME="$TMPDIR/home"
              mkdir -p "$HOME"
              cp -R ${example.dir} source
              chmod -R u+w source
              cd source
              blood check
              blood test
              actual="$(${packaged.${name}}/bin/${name})"
              test "$actual" = ${lib.escapeShellArg example.expected}
              touch "$out"
            '') examples;
        in {
          packages = packaged // {
            inherit blood;
            default = blood;
            inherit (tools) tack rom;
          };
          apps = lib.mapAttrs (name: package: {
            type = "app";
            program = "${package}/bin/${name}";
          }) packaged;
          inherit checks;
          devShells = {
            default = pkgs.mkShell {
              packages = [ blood pkgs.git ];
              BLOOD_CPU = "generic";
            };
            tack = pkgs.mkShell {
              packages = [ blood pkgs.git ] ++ (with tools; [
                tack rom fish starship mcfly mcfly-fzf fzf zoxide fd eza jq
              ]);
              BLOOD_CPU = "generic";
              MCFLY_FUZZY = "2";
              MCFLY_KEY_SCHEME = "vim";
            };
          };
        };
    in {
      packages = each (system: (perSystem system).packages);
      apps = each (system: (perSystem system).apps);
      checks = each (system: (perSystem system).checks);
      devShells = each (system: (perSystem system).devShells);
    };
}
