#!/bin/zsh
# Builds Partgeist.app for `avosync release` (avocado.json → build.command).
# avosync runs builds in a login shell, which does not read ~/.zshrc, so node/pnpm installed
# through nvm are not on PATH: load nvm here when it exists.
# Product: target/release/bundle/macos/Partgeist.app (relative to the repo root).
set -euo pipefail

cd "${0:A:h}/.."

export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  set +u; source "$NVM_DIR/nvm.sh"; set -u
fi

for tool in pnpm cargo; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "avocado-build: $tool not found on PATH" >&2
    exit 1
  fi
done

cd apps/desktop
pnpm install --frozen-lockfile
pnpm tauri build --bundles app
