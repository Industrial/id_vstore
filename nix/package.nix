# id_vstore as a Nix package: buildRustPackage over the library, so the
# derivation is its test run (cargo test in checkPhase, golden fixtures
# included). It installs nothing; consumers take the crate from crates.io
# (`nix-store-core = { package = "id_vstore", … }`) and vendor it from their
# own Cargo.lock.
#
# The tests that read this machine's store (/nix/store, /nix/var/nix/db) find
# none in the sandbox and pass vacuously; the fixture-only ones run in full.
{
  lib,
  rustPlatform,
}: let
  manifest = (lib.importTOML ../Cargo.toml).package;
in
  rustPlatform.buildRustPackage {
    pname = manifest.name;
    inherit (manifest) version;

    src = lib.fileset.toSource {
      root = ../.;
      fileset = lib.fileset.unions [
        ../Cargo.toml
        ../Cargo.lock
        ../build.rs
        ../src
        ../tests/fixtures
      ];
    };

    cargoLock.lockFile = ../Cargo.lock;

    # Link rusqlite's bundled SQLite: nixpkgs' cargoUseSystemLibs hook would point libsqlite3-sys at a system libsqlite3 that is not there (`cannot find -lsqlite3`).
    dontCargoUseSystemLibs = true;

    doCheck = true;

    # A library: nothing to install but the proof that it built and passed.
    postInstall = ''
      mkdir -p $out
      echo "id_vstore: tests passed" > $out/passed
    '';

    meta = {
      inherit (manifest) description;
      homepage = manifest.repository;
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
    };
  }
