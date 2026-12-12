#!/bin/zsh
# Local gate (replaces CI): format, lint, generated types, tests and the web build.
# Exits non-zero on the first failure.
set -euo pipefail

cd "${0:A:h}/.."

export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  set +u; source "$NVM_DIR/nvm.sh"; set -u
fi

(
  cd apps/desktop
  pnpm install --frozen-lockfile --silent
  pnpm -s format:check
  pnpm -s check
  # crates/server embeds dist at compile time, so build it before cargo.
  pnpm -s build
)

cargo fmt --all -- --check
cargo clippy --workspace --all-targets -q -- -D warnings
cargo test --workspace -q

(
  cd apps/desktop
  pnpm -s gen:types
  git diff --exit-code -- src/lib/types
)

echo "check: ok"
