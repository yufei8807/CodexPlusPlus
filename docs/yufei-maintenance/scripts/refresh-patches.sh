#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${ROOT_DIR}/manifest.json"
PATCH_ROOT="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("patch_root", "patches"))' "${MANIFEST}")"
PATCHES_DIR="${ROOT_DIR}/${PATCH_ROOT}"
USER_SCRIPTS_DIR="${ROOT_DIR}/user_scripts"
BASE_TAG="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["base_tag"])' "${MANIFEST}")"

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
  src="${CHECKOUT_DIR}/${rel}"
  patch_file="${PATCHES_DIR}/${rel}.patch"
  if [[ ! -f "${src}" ]]; then
    echo "Missing source file: ${src}"
    exit 1
  fi

  mkdir -p "$(dirname "${patch_file}")"
  base_tmp="$(mktemp "${TMPDIR:-/tmp}/codexpp-base-XXXXXX")"
  if ! git -C "${CHECKOUT_DIR}" show "tags/${BASE_TAG}:${rel}" > "${base_tmp}"; then
    echo "Missing base file at ${BASE_TAG}: ${rel}"
    rm -f "${base_tmp}"
    exit 1
  fi

  if diff -u \
    --label "a/${rel}" \
    --label "b/${rel}" \
    "${base_tmp}" "${src}" > "${patch_file}"; then
    :
  else
    status=$?
    if [[ ${status} -ne 1 ]]; then
      rm -f "${base_tmp}"
      exit "${status}"
    fi
  fi

  rm -f "${base_tmp}"
  echo "Refreshed patch: ${rel}"
done

if [[ -f "${HOME}/.config/Codex++/user_scripts/market-codex-context-used-meter.js" ]]; then
  cp "${HOME}/.config/Codex++/user_scripts/market-codex-context-used-meter.js" \
    "${USER_SCRIPTS_DIR}/market-codex-context-used-meter.js"
  echo "Refreshed user script: market-codex-context-used-meter.js"
fi
