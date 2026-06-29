#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${ROOT_DIR}/manifest.json"
PATCH_ROOT="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("patch_root", "patches"))' "${MANIFEST}")"
PATCHES_DIR="${ROOT_DIR}/${PATCH_ROOT}"
USER_SCRIPTS_DIR="${ROOT_DIR}/user_scripts"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <checkout_dir>"
  exit 1
fi

CHECKOUT_DIR="$1"

if ! git -C "${CHECKOUT_DIR}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Not a git checkout: ${CHECKOUT_DIR}"
  exit 1
fi

tracked_files=()
while IFS= read -r line; do
  tracked_files+=("${line}")
done < <(python3 -c '
import json, sys
data = json.load(open(sys.argv[1]))
items = data.get("tracked_files") or data.get("tracked_overrides") or []
for item in items:
    print(item)
' "${MANIFEST}")

for rel in "${tracked_files[@]}"; do
  patch_file="${PATCHES_DIR}/${rel}.patch"
  if [[ ! -f "${patch_file}" ]]; then
    echo "Missing patch file: ${patch_file}"
    exit 1
  fi
  if ! git -C "${CHECKOUT_DIR}" apply --check "${patch_file}"; then
    echo "Patch failed to apply cleanly: ${patch_file}"
    exit 1
  fi
  git -C "${CHECKOUT_DIR}" apply "${patch_file}"
  echo "Applied patch: ${rel}"
done

mkdir -p "${HOME}/.config/Codex++/user_scripts"
while IFS= read -r -d '' file; do
  base="$(basename "${file}")"
  cp "${file}" "${HOME}/.config/Codex++/user_scripts/${base}"
  echo "Installed user script: ${base}"
done < <(find "${USER_SCRIPTS_DIR}" -type f -print0)

echo
echo "Customization summary:"
git -C "${CHECKOUT_DIR}" diff --stat
