#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RESULTS_DIR="$ROOT/results"
RLOX="${RLOX_CMD:-r-lox}"

mkdir -p "$RESULTS_DIR"

echo "Compiling C programs..."
for dir in "$ROOT"/*/; do
  name=$(basename "$dir")
  c_file="$dir/$name.c"
  if [[ -f "$c_file" ]]; then
    gcc -O2 -o "$dir/$name" "$c_file"
    echo "  compiled $name"
  fi
done


BENCHMARKS=(fibonacci for_sum collatz collatz_sequence counter hello_world)

for name in "${BENCHMARKS[@]}"; do
  dir="$ROOT/$name"
  lox_file="$dir/$name.lox"
  rb_file="$dir/$name.rb"
  c_bin="$dir/$name"

  if [[ ! -f "$lox_file" || ! -f "$rb_file" || ! -f "$c_bin" ]]; then
    echo "Skipping $name (missing files)"
    continue
  fi

  echo "=== $name ==="
  hyperfine \
    --warmup 5 \
    --runs 20 \
    --export-markdown "$RESULTS_DIR/$name.md" \
    --export-json "$RESULTS_DIR/$name.json" \
    -n "r-lox" "$RLOX $lox_file" \
    -n "ruby"  "ruby $rb_file" \
    -n "C"     "$c_bin"
  echo ""
done

echo "Results saved to $RESULTS_DIR/"
