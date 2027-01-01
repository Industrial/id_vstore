{
  description = "id_vstore: Nix store primitives in Voltaic (store paths, nix32, hashes, NAR, narinfo, signing, .drv, the store database)";

  # Consumers set `inputs.nixpkgs.follows`, so this pin only matters for
  # building the repository on its own. The flake takes nothing from devenv:
  # devenv.nix is the development environment, this file is what consumers get.
  #
  # flake.lock pins the nixpkgs whose paths src/drvwrite_golden.vlt holds: the
  # drvwrite-oracle check compares them. A nixpkgs bump moves them, and then
  # flake.lock and src/drvwrite_golden.vlt move together.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    manifest = builtins.fromTOML (builtins.readFile ./Cargo.toml);
  in {
    packages = forAllSystems (pkgs: rec {
      id_vstore = pkgs.callPackage ./nix/package.nix {};
      default = id_vstore;
    });

    overlays.default = final: _prev: {
      id_vstore = final.callPackage ./nix/package.nix {};
    };

    checks = forAllSystems (pkgs: let
      inherit (pkgs) lib;
      pkg = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      # A claim: the attribute set of facts equals what is expected, else the
      # check fails with both.
      claim = name: actual: expected:
        if actual == expected
        then pkgs.runCommand "id_vstore-${name}" {} "touch $out"
        else throw "id_vstore check ${name}: expected ${builtins.toJSON expected}, got ${builtins.toJSON actual}";
    in
      {
        # The package builds with its tests on (nix/package.nix: doCheck).
        package = pkg;

        # The package is the crate: name, version, Cargo.lock vendoring, the
        # pins every consumer has to share, the fixtures the golden tests read.
        package-shape =
          claim "package-shape" {
            inherit (pkg) pname;
            inherit (pkg) version;
            vendorsFromCargoLock = (pkg.cargoHash or null) == null && pkg ? cargoDeps;
            # One id_effect version per build, pinned exactly; Voltaic pinned.
            idEffect = manifest.dependencies.id_effect;
            voltaic = manifest.build-dependencies.voltaic-driver;
            fixtures = map (f: builtins.pathExists "${pkg.src}/tests/fixtures/${f}") ["paths.json" "drvs.json" "nar-tree.json"];
            noMainProgram = !(pkg.meta ? mainProgram);
            linuxOnly = builtins.all (lib.hasSuffix "-linux") pkg.meta.platforms;
          } {
            pname = manifest.package.name;
            inherit (manifest.package) version;
            vendorsFromCargoLock = true;
            idEffect = "=0.15.0";
            voltaic = "=3.1.0";
            fixtures = [true true true];
            noMainProgram = true;
            linuxOnly = true;
          };
      }
      // lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
        # The `.drv` writer's oracle: Nix's own paths for the derivation
        # src/drvwrite_golden.vlt emits, on flake.lock's nixpkgs, equal the
        # constants the Voltaic writer has to reproduce byte for byte.
        drvwrite-oracle = let
          oracle = import ./nix/drvwrite-oracle.nix {inherit pkgs;};
        in
          claim "drvwrite-oracle" {inherit (oracle) drv out bashDrv;} {
            drv = "/nix/store/4aadlf2xrqfx10yfkkrzdr7ihbhcnlhy-s1b-hello.drv";
            out = "/nix/store/p65cg6592lrxg822n2inhxlbvdjazy3z-s1b-hello";
            bashDrv = "/nix/store/kflvs7jxvlz0ipa80jxkn0dpgngnn53s-bash-interactive-5.3p20.drv";
          };
      });

    formatter = forAllSystems (pkgs: pkgs.alejandra);
  };
}
