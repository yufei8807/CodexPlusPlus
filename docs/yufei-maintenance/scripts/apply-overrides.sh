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

if [[ ! -d "${CHECKOUT_DIR}/.git" ]]; then
  echo "Not a git checkout: ${CHECKOUT_DIR}"
  exit 1
fi

while IFS= read -r -d '' file; do
  rel="${file#"${OVERRIDES_DIR}/"}"
  dest="${CHECKOUT_DIR}/${rel}"
  mkdir -p "$(dirname "${dest}")"
  cp "${file}" "${dest}"
  echo "Applied override: ${rel}"
done < <(find "${OVERRIDES_DIR}" -type f -print0)

mkdir -p "${HOME}/.config/Codex++/user_scripts"
while IFS= read -r -d '' file; do
  base="$(basename "${file}")"
  cp "${file}" "${HOME}/.config/Codex++/user_scripts/${base}"
  echo "Installed user script: ${base}"
done < <(find "${USER_SCRIPTS_DIR}" -type f -print0)

echo
echo "Override summary:"
git -C "${CHECKOUT_DIR}" diff --stat
