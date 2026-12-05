#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "Running scanner tests..."
ruby test/scanner_test.rb

echo
echo "================================================"
echo
echo "Running parser tests..."
ruby test/parser_test.rb

echo
echo "================================================"
echo
echo "Running environment tests..."
ruby test/environment_test.rb

echo
echo "================================================"
echo
echo "Running interpreter tests..."
ruby test/interpreter_test.rb

echo
echo "================================================"
echo
echo "Running function tests..."
ruby test/function_test.rb

echo
echo "================================================"
echo
echo "Running integration tests..."
ruby test/integration_test.rb

echo
echo "================================================"
echo
echo "Running debugger tests..."
ruby test/debugger_test.rb

echo
echo "================================================"
echo
echo "Running debugger integration tests..."
ruby test/debugger_integration_test.rb

echo
echo "================================================"
echo
echo "Running RuboCop (layout)..."
bundle exec rubocop --only Layout

echo
echo "================================================"
echo
echo "Running RuboCop (static analysis)..."
bundle exec rubocop --except Layout

echo "All checks passed."
