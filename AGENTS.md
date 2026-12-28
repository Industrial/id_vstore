# Agent instructions

id_vstore is one small library in its own repository: a crate (`id_vstore`,
library `nix_store_core`) and a flake (package, overlay, checks). It holds the
Nix store primitives the Voltaic store tools share (vcache, vgc, vdiff, vwhy,
vverify and the rest), extracted from `rust/tools/nix-store-core` in
Industrial/nixos-dotfiles. It is part of a set of `id_v*` tools kept on each
other's latest releases by [equilibrium](https://github.com/Industrial/equilibrium).

Consumers take it under its old name, so their source does not change:

```toml
nix-store-core = { package = "id_vstore", version = "=0.1.0" }
```

## Layout

| Path | What |
|------|------|
| `src/*.vlt` | The modules (README.md lists each one's items) |
| `src/lib.rs` | `include!`s of the generated Rust |
| `tests/fixtures` | Golden fixtures from C++ Nix (`tests/gen-fixtures.sh` regenerates them) |
| `nix/package.nix` | The package: the library's test run, from `Cargo.lock` alone |
| `nix/drvwrite-oracle.nix` | The `.drv` writer's oracle, checked by `checks.drvwrite-oracle` |
| `devenv.nix` | The development environment; `flake.nix` never imports it |

## Commands

Run everything through devenv; nothing else is assumed on PATH.

```sh
devenv shell -- check       # fmt, clippy, tests, cargo package
devenv shell -- check-nix   # alejandra, nix flake check
devenv shell -- coverage    # cargo llvm-cov, then id_vcov check
devenv test                 # check and check-nix: the CI gate
```

## Rules

- Source is Voltaic (`.vlt`) on id_effect. Hand-written Rust only in `rust` blocks
  where a system call needs it. No hand-rolled loops, timers or retries around
  effects.
- Voltaic and id_effect are pinned exactly (`=x.y.z`). Every crate that links
  id_vstore must pin the same id_effect: types from two versions do not unify.
- `flake.lock`'s nixpkgs and `src/drvwrite_golden.vlt` move together: the
  oracle check compares Nix's paths on that nixpkgs with the golden constants.
- `Cargo.lock` is committed and is what Nix builds from. Never hand-edit it.
- Commits are conventional (`feat:`, `fix:`, `chore:` …): equilibrium picks the
  next release version from them.

## Releases

A tag `vX.Y.Z` is a release. `publish.yml` checks the tag against Cargo.toml's
version, creates the GitHub Release, attaches the .crate, SBOM and build
provenance, and publishes to crates.io. Tags are not signed. Consumers pin the
crate exactly, and equilibrium moves that pin.
