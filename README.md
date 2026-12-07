# blc-diagrams

A modular Binary Lambda Calculus (BLC) CLI and diagram renderer built on `tromp/AIT`, pinned via `nixtamal`, and compiled through `build.nix` and `Makefile`.

## Layout

- `build.nix` — Thin Nix derivation importing `./nix/tamal`, fetching `tromp/AIT`, and calling `make`.
- `Makefile` — Compiles `blc` and `blc-png`.
- `src/blc.hs` — Entrypoint handling CLI flags, `stdin` pipes, files, and interactive REPL mode.
- `src/Cli.hs` — Argument parser and help output.
- `src/Render.hs` — Unicode `λ` normalization, BLC binary/hex bitpacking, and `blc-png` invocation.
- `src/png_encode.c` — C99 `P1` PBM reader and nearest-neighbor PNG encoder (`zlib`).

## Build

```bash
nix-build build.nix

```

## Usage

### Direct positional expression

```bash
./result/bin/blc 'λn.λf.n(λc.λa.λb.c b(λx.a (b x)))(λx.λy.x)(λx.x)f'
./result/bin/blc 'λn.λf.n(λc.λa.λb.c b(λx.a (b x)))(λx.λy.x)(λx.x)f' -m bin
./result/bin/blc 'λn.λf.n(λc.λa.λb.c b(λx.a (b x)))(λx.λy.x)(λx.x)f' -m hex
./result/bin/blc 'λn.λf.n(λc.λa.λb.c b(λx.a (b x)))(λx.λy.x)(λx.x)f' -o pred.png -s 24

```

### Pipe from stdin or read a `.lam` file

```bash
echo '(\f\x. f (f x))' | ./result/bin/blc -m boxchar
./result/bin/blc -f term.lam -m diagram

```

### Interactive REPL

```bash
./result/bin/blc -i

```

