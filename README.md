# blood-basics

A small playground for learning [Blood](https://github.com/anomalyco/blood). Each example is a standalone package with tests alongside the code. The compiler is pinned to 0.0.25.

Blood is pre-alpha and can change without backward compatibility. Upstream warns that its cryptography and TLS implementations are unaudited. Keep them out of production work.

## Start

On x86-64 or AArch64 Linux with Nix flakes enabled, run

```sh
nix develop
python3 tools/blood_project.py run --file examples/01_hello/src/main.blood
python3 tools/blood_project.py test --all
```

The shell supplies the pinned compiler, LLVM and Clang. The first invocation may download the compiler archive and build its Nix dependencies. Set `BLOOD_CPU=generic` if you need portable code generation.

## Tack and rom trial

From the root of **blood-basics**, start the optional Fish shell.

```sh
nix develop .#tack --command fish
```

Inside it, build the pinned Blood compiler with rom and run an example.

```fish
rom build .#blood -- --no-link
python3 tools/blood_project.py run --file examples/01_hello/src/main.blood
```

The trial uses [tack](https://github.com/manic-systems/tack) for the tools in this shell. Its pins live in `.tack/pins.toml` and `.tack/pins.lock.json`. Run `tack look` to inspect upstream changes and `tack update` to update the trial lock. Review the diff before committing. The Blood compiler and default shell still use `flake.lock`. See `LICENSE.tack` for the resolver license.

## RSCode

Once the Blood profile is available in [nix-pilot](https://github.com/sguzman/nix-pilot), open this directory with

```sh
nix run github:sguzman/nix-pilot#rscode-blood -- .
```

The profile provides Blood syntax highlighting, language-server diagnostics and navigation, and project tasks. Open an example's `src/main.blood` and use **Ctrl+Shift+B** to run it. Use **Run Task** for checking, testing, linting and building. **F5** builds and debugs the active example with CodeLLDB. Keep the active file inside the package's `src/` directory.

The checked-in `.vscode/` files also provide terminal tasks for an editor opened inside `nix develop`. Debugging requires CodeLLDB.

## Examples

| Package | Topic |
| --- | --- |
| [01_hello](examples/01_hello/src/main.blood) | Functions, strings, output and tests |
| [02_gcd](examples/02_gcd/src/main.blood) | Integers and loops |
| [03_vectors](examples/03_vectors/src/main.blood) | Vectors, sorting and optional values |
| [04_failures](examples/04_failures/src/main.blood) | Typed failures and recovery |

## Commands

```sh
python3 tools/blood_project.py check --all
python3 tools/blood_project.py test --all
python3 tools/blood_project.py lint --all
python3 tools/blood_project.py build --file examples/02_gcd/src/main.blood
```

To add an experiment, create `examples/<name>/package.blood` and `src/main.blood`. Give the package and namespace the same name, and set the entry to `<name>.main`. The helper discovers packages directly under `examples/`.

The compiler package is adapted from [Densia's Blood integration](https://github.com/sguzman/densia/blob/main/nix/blood.nix). See the [upstream guide](https://github.com/anomalyco/blood/tree/v0.0.25/docs/guide) for language details.
