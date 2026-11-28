<p align="left">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://nikrun.dev/brand/nikrun-lockup-dark-mono.svg">
    <img alt="Nikrun" src="https://nikrun.dev/brand/nikrun-lockup-light.svg" height="52">
  </picture>
</p>

# Nikrun GitHub Actions Example

[![Build Matrix](https://github.com/nikrun/github-example/actions/workflows/build.yml/badge.svg)](https://github.com/nikrun/github-example/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](./LICENSE)
[![Website: nikrun.dev](https://img.shields.io/badge/website-nikrun.dev-0b0e14)](https://nikrun.dev)

> **Minimal cross-platform Free Pascal & Object Pascal CLI starter demonstrating declarative `nik.yaml` matrix builds with [`nikrun/github-setup-nik`](https://github.com/nikrun/github-setup-nik).**

---

This repository shows how to compile and verify a native **Free Pascal & Object Pascal** command-line application across **Linux**, **macOS**, and **Windows** (`x86_64` & `aarch64`) on every push to `main` using the **`nik` CLI** and GitHub Actions.

## Local Usage

```bash
# Compile optimized release binary into .nik/bin/github-example(.exe)
nik build -p release

# Run the compiled CLI
./.nik/bin/github-example "Nikrun"
```

Example output:

```text
Hello, Nikrun! Greetings from Nikrun.
  Target  : aarch64-win64 (windows)
  Compiler: Free Pascal 3.3.1
  Profile : release
```

## Matrix Workflow (`.github/workflows/build.yml`)

Every push to `main` compiles and runs the native executable across six GitHub-hosted runners:

- `ubuntu-24.04` (`x86_64-linux`) & `ubuntu-24.04-arm` (`aarch64-linux`)
- `macos-15-intel` (`x86_64-darwin`) & `macos-latest` (`aarch64-darwin`)
- `windows-latest` (`x86_64-win64`) & `windows-11-arm` (`aarch64-win64`)

---

## License

Released under the [MIT License](./LICENSE) — feel free to fork or copy this template for your own projects.
