<p align="left">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://nikrun.dev/brand/nikrun-lockup-dark-mono.svg">
    <img alt="Nikrun" src="https://nikrun.dev/brand/nikrun-lockup-light.svg" height="52">
  </picture>
</p>

# Nikrun Examples

[![Examples](https://github.com/nikrun/examples/actions/workflows/examples.yml/badge.svg)](https://github.com/nikrun/examples/actions/workflows/examples.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)
[![Website: nikrun.dev](https://img.shields.io/badge/website-nikrun.dev-0b0e14)](https://nikrun.dev)

> **Small, self-contained Free Pascal & Object Pascal projects that show what Nikrun can do: build, run, test and debug with the `nik` CLI and in VS Code.**

[nikrun.dev](https://nikrun.dev) · [CLI](https://github.com/nikrun/cli) · [SDKs](https://github.com/nikrun/sdk) · [VS Code Extension](https://github.com/nikrun/vscode) · [GitHub Action](https://github.com/nikrun/github-setup-nik) · [Website](https://github.com/nikrun/web) · **[Examples](https://github.com/nikrun/examples)**

---

Every example lives in its own folder with its own `nik.yaml`. Open the folder (or this repository) in VS Code with the Nikrun extension, or use the `nik` CLI directly.

| Example | What it shows |
|---|---|
| [`hello`](./hello) | Minimal CLI with a unit, unit tests (`nik test`), debug and release profiles |
| [`roman`](./roman) | Roman numeral converter (`roman 1983` gives MCMLXXXIII, `roman XLII` gives 42, `roman --year`): table-driven tests, edge cases, exit codes |
| [`snake`](./snake) | Terminal Snake game: game logic separated from the screen and covered by unit tests, interactive, ideal for screen recordings |

## Usage

```bash
cd hello

nik test                 # run the unit tests
nik build -p release     # build an optimized binary into .nik/bin/
./.nik/bin/hello Nikrun  # run it
```

Example output:

```text
Hello, Nikrun! Greetings from Nikrun.
  Target  : aarch64-win64 (windows)
  Compiler: Free Pascal 3.3.1
  Profile : release
```

## Continuous integration

`.github/workflows/examples.yml` tests and builds every example on six GitHub-hosted runners (Linux, macOS and Windows, `x86_64` and `aarch64`) with [`nikrun/github-setup-nik`](https://github.com/nikrun/github-setup-nik). To add an example, create a folder and list it in the workflow's `example` matrix.

## Layout of an example

```text
<name>/
  nik.yaml            # manifest (program:)
  src/                # program, units and tests
    <Unit>.pas
    <Unit>.Test.pas   # tests next to the unit, discovered by nik test
```

---

## License

Released under the [MIT License](./LICENSE).
