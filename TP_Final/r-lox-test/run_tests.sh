#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INTERPRETER="r-lox"

RED='\033[0;31m'
GREEN='\033[0;32m'
BOLD='\033[1m'
NC='\033[0m'

pass=0
fail=0
failed_files=()

for file in "$SCRIPT_DIR"/*.lox; do
  name=$(basename "$file")

  output=$("$INTERPRETER" "$file" 2>&1)
  exit_code=$?

  if [ $exit_code -ne 0 ] || echo "$output" | grep -q "^ERROR$"; then
    printf "${RED}FAIL${NC}  %s\n" "$name"
    echo "$output" | sed 's/^/      /'
    fail=$((fail + 1))
    failed_files+=("$name")
  else
    printf "${GREEN}PASS${NC}  %s\n" "$name"
    pass=$((pass + 1))
  fi
done

echo
printf "${BOLD}%d passed, %d failed${NC}\n" "$pass" "$fail"

if [ ${#failed_files[@]} -gt 0 ]; then
  printf "${RED}Failed:${NC} %s\n" "${failed_files[*]}"
  exit 1
fi
