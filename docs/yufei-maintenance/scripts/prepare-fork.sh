#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${ROOT_DIR}/manifest.json"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <checkout_dir>"
  exit 1
fi

CHECKOUT_DIR="$1"
FORK_URL="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["fork_url"])' "${MANIFEST}")"
UPSTREAM_URL="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["upstream_url"])' "${MANIFEST}")"

if [[ -d "${CHECKOUT_DIR}/.git" ]]; then
  echo "Using existing repository: ${CHECKOUT_DIR}"
else
  git clone "${FORK_URL}" "${CHECKOUT_DIR}"
fi

if git -C "${CHECKOUT_DIR}" remote get-url upstream >/dev/null 2>&1; then
  git -C "${CHECKOUT_DIR}" remote set-url upstream "${UPSTREAM_URL}"
else
  git -C "${CHECKOUT_DIR}" remote add upstream "${UPSTREAM_URL}"
fi

git -C "${CHECKOUT_DIR}" remote set-url origin "${FORK_URL}"
git -C "${CHECKOUT_DIR}" fetch --tags origin
git -C "${CHECKOUT_DIR}" fetch --tags upstream

echo
echo "Fork is ready at: ${CHECKOUT_DIR}"
echo "Next step:"
echo "  ${SCRIPT_DIR}/upgrade-to-tag.sh ${CHECKOUT_DIR@Q} v1.2.9"
