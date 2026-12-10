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

[nikrun.dev](https://nikrun.dev) · [CLI](https://github.com/nikrun/cli) · [SDKs](https://github.com/nikrun/sdk) · [VS Code Extension](https://github.com/nikrun/vscode) · [GitHub Action](https://github.com/nikrun/github-setup) · [Website](https://github.com/nikrun/web) · **[Examples](https://github.com/nikrun/examples)**

---

Every example lives in its own folder with its own `nik.yaml`. Open the folder (or this repository) in VS Code with the Nikrun extension, or use the `nik` CLI directly.

| Example | What it shows |
|---|---|
| [`hello`](./hello) | Minimal CLI with a unit, unit tests and debug and release profiles |
| [`roman`](./roman) | Roman numeral converter: table-driven tests, edge cases, exit codes |
| [`snake`](./snake) | Terminal Snake game with unit-tested game logic, ideal for screen recordings |
| [`mormot-httpserver`](./mormot-httpserver) | Lean mORMot 2 HTTP & JSON API server (`THttpAsyncServer`) integrated via Git URL in `nik.yaml` |
| [`mormot-resthttpserver`](./mormot-resthttpserver) | mORMot 2 in-memory ORM & interface-based SOA server (`TRestServerFullMemory` + `TRestHttpServer`) |
| [`mormot-miniwebapp`](./mormot-miniwebapp) | Self-contained Kanban mini web app (embedded HTML/CSS/JS SPA + mORMot 2 JSON API) |

## Quick start

`nik run` accepts a GitHub URL, so there is nothing to clone or install besides `nik`:

```bash
nik run https://github.com/nikrun/examples/tree/main/snake
nik run https://github.com/nikrun/examples/tree/main/roman
nik run https://github.com/nikrun/examples/tree/main/hello

# mORMot 2 web server examples (listen on http://localhost:8080 by default)
nik run https://github.com/nikrun/examples/tree/main/mormot-httpserver
nik run https://github.com/nikrun/examples/tree/main/mormot-resthttpserver
nik run https://github.com/nikrun/examples/tree/main/mormot-miniwebapp
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="./media/snake-dark.gif">
  <img alt="Playing Snake in the terminal, started with nik run" src="./media/snake-light.gif" width="720">
</picture>

## Clone, test and build

```bash
git clone https://github.com/nikrun/examples
cd examples/hello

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

`.github/workflows/examples.yml` tests and builds every example on six GitHub-hosted runners (Linux, macOS and Windows, `x86_64` and `aarch64`) with [`nikrun/github-setup`](https://github.com/nikrun/github-setup). To add an example, create a folder and list it in the workflow's `example` matrix.

## Layout of an example

```text
<name>/
  nik.yaml            # manifest (program:)
  nik.lock            # pinned lockfile for Git dependencies (when present)
  src/                # program, units and tests
    <Unit>.pas
    <Unit>.Test.pas   # tests next to the unit, discovered by nik test
```

---

## License

Released under the [MIT License](./LICENSE).
