# blc-diagrams

A modular Binary Lambda Calculus (BLC) diagram and encoding CLI built on top of `tromp/AIT`, pinned with `nixtamal`, and compiled via `Makefile` and `default.nix`.

## Architecture

- **`default.nix`** — Thin Nix entry function importing `./nix/tamal`, fetching `tromp/AIT`, and invoking `make`.
- **`nix/tamal/`** — Pinned inputs (`nixpkgs`) managed with `nixtamal`.
- **`Makefile`** — Builds both `blc-diagram` (`ghc`) and `blc-png` (`cc` + `-lz`).
- **`src/Main.lhs`** — CLI front end supporting inline expressions (`-e` / `--expr`), `.lam` files, output modes (`-m` / `--mode`), and direct PNG rendering (`-o` / `--out`, `-s` / `--scale`).
- **`src/pbm2png.c`** — Standalone C99 `P1` PBM reader and nearest-neighbor PNG encoder using `zlib`.

## Build

```bash
nix-build default.nix

```

Built binaries appear in `./result/bin/blc-diagram` and `./result/bin/blc-png`.

## Usage

### Inline expression to box-drawing diagram

```bash
PATH="$PWD/result/bin:$PATH" blc-diagram -e 'λn.λf.n(λc.λa.λb.c b(λx.a (b x)))(λx.λy.x)(λx.x)f' -m boxchar

```

### Inline expression to scaled PNG

```bash
PATH="$PWD/result/bin:$PATH" blc-diagram -e 'λn.λf.n(λc.λa.λb.c b(λx.a (b x)))(λx.λy.x)(λx.x)f' -o pred-diagram.png -s 24

```

### From a `.lam` file or other modes

```bash
./result/bin/blc-diagram -m diagram path/to/term.lam
./result/bin/blc-diagram -e '\f\x. f (f x)' -m bin
./result/bin/blc-diagram -e '\f\x. f (f x)' -m hex
./result/bin/blc-png -s 24 input.pbm output.png

```

## Updating Pinned Inputs

```bash
nixtamal refresh && nixtamal lock

```

