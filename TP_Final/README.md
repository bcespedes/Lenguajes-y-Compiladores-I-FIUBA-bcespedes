# r-lox

A Lox language interpreter written in Ruby.

## Requirements

- Ruby >= 3.3
- Bundler (`gem install bundler`)

## Installation

Clone the repository and run the install script:

```bash
git clone <repo-url>
cd r-lox
bash scripts/install.sh
```

This will:
1. Install Ruby dependencies via Bundler
2. Build and install the `r-lox` gem locally

After that, `r-lox` is available as a command:

```bash
r-lox program.lox
```

To use the built-in debugger:

```bash
r-lox --debug program.lox
```

## Running tests

```bash
bash scripts/test.sh
```