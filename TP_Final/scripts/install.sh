#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "Installing Ruby dependencies..."
bundle install

echo "Building gem..."
gem build "$ROOT/r-lox.gemspec" --output "$ROOT/r-lox.gem" --quiet

echo "Installing r-lox..."
gem install "$ROOT/r-lox.gem" --local --no-document --ignore-dependencies --user-install

rm "$ROOT/r-lox.gem"

echo "Writing launcher..."
GEM_VERSION=$(ruby -e "puts Gem::Specification.load('$ROOT/r-lox.gemspec').version")
GEM_USER_DIR=$(ruby -e "puts Gem.user_dir")
GEM_MAIN="$GEM_USER_DIR/gems/r-lox-$GEM_VERSION/main.rb"
WRAPPER="$GEM_USER_DIR/bin/r-lox"

cat > "$WRAPPER" <<LAUNCHER
#!/usr/bin/env bash
exec ruby "$GEM_MAIN" "\$@"
LAUNCHER
chmod +x "$WRAPPER"

echo "Done. Run 'r-lox <file>' to use the interpreter."
