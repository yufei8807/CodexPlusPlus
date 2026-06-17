#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
OVERRIDES_DIR="${ROOT_DIR}/overrides"
USER_SCRIPTS_DIR="${ROOT_DIR}/user_scripts"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <checkout_dir>"
  exit 1
fi

CHECKOUT_DIR="$1"

files=(
  "assets/inject/renderer-inject.js"
  "apps/codex-plus-manager/src/App.tsx"
  "apps/codex-plus-launcher/src/main.rs"
  "crates/codex-plus-core/src/settings.rs"
  "crates/codex-plus-core/src/launcher.rs"
)

for rel in "${files[@]}"; do
  src="${CHECKOUT_DIR}/${rel}"
  dest="${OVERRIDES_DIR}/${rel}"
  if [[ ! -f "${src}" ]]; then
    echo "Missing source file: ${src}"
    exit 1
  fi
  mkdir -p "$(dirname "${dest}")"
  cp "${src}" "${dest}"
  echo "Refreshed override: ${rel}"
done

if [[ -f "${HOME}/.config/Codex++/user_scripts/market-codex-context-used-meter.js" ]]; then
  cp "${HOME}/.config/Codex++/user_scripts/market-codex-context-used-meter.js" \
    "${USER_SCRIPTS_DIR}/market-codex-context-used-meter.js"
  echo "Refreshed user script: market-codex-context-used-meter.js"
fi
