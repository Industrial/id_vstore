# Changelog

## 0.3.2 - 2027-01-02

### Fixes and other changes

- chore(deps): bump 2 dependencies to their latest releases (#14) (ecab62d)

## 0.3.1 - 2027-01-01

### Fixes and other changes

- chore(deps): bump id_effect to v0.15.0 (#11) (84b1f17)

## 0.3.0 - 2026-12-31

### Breaking

- fix(deps)!: rusqlite 0.41, bundling SQLite 3.54.1 (RUSTSEC-2026-0459) (#8) (5351cd9)

## 0.2.0 - 2026-12-31

### Features

- feat(pathinfo): nix path-info over the store database, from assay's nixstore (#6) (72e1d10)

## 0.1.2 - 2026-12-31

### Fixes and other changes

- fix(deps): back to id_effect 0.13.0 (#4) (b08aa4a)

## 0.1.1 - 2026-12-30

### Fixes and other changes

- chore(deps): bump id_effect to v0.14.0 (#2) (4c2420f)

## 0.1.0 - 2026-12-28

First release, extracted from `rust/tools/nix-store-core` in
Industrial/nixos-dotfiles with its history. The library keeps the name
`nix_store_core`; take it as
`nix-store-core = { package = "id_vstore", version = "=0.1.0" }`.

- Store paths, nix32, SHA-256 forms, NAR serialisation and hashing, narinfo,
  signatures, `.drv` parsing and writing, read-only store database queries,
  profile generations, and the daemon worker protocol client.
- `test-support` feature: store databases with Nix's schema for consumers' tests.
