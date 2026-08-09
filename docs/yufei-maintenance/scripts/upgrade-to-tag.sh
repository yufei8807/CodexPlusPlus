#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${ROOT_DIR}/manifest.json"
SNAPSHOT_DIR="$(mktemp -d "${TMPDIR:-/tmp}/codexpp-maint-XXXXXX")"

if ! command -v npm >/dev/null 2>&1; then
  for candidate in \
    "/Users/yufei/.nvm/versions/node/v24.16.0/bin" \
    "/Users/yufei/.nvm/versions/node/v22.15.1/bin" \
    "/Users/yufei/.nvm/versions/node/v20.18.0/bin" \
    "/opt/homebrew/bin" \
    "/usr/local/bin"
  do
    if [[ -x "${candidate}/npm" ]]; then
      export PATH="${candidate}:${PATH}"
      break
    fi
  done
fi

if [[ -d "/Users/yufei/.cargo/bin" ]]; then
  export PATH="/Users/yufei/.cargo/bin:${PATH}"
fi

cleanup() {
  rm -rf "${SNAPSHOT_DIR}"
}
trap cleanup EXIT

cp -R "${ROOT_DIR}/." "${SNAPSHOT_DIR}/"
APPLY_SCRIPT="${SNAPSHOT_DIR}/scripts/apply-customizations.sh"

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <checkout_dir> <tag> [--install]"
  exit 1
fi

CHECKOUT_DIR="$1"
TARGET_TAG="$2"
INSTALL_FLAG="${3:-}"
FORK_URL="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["fork_url"])' "${MANIFEST}")"
UPSTREAM_URL="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["upstream_url"])' "${MANIFEST}")"
BRANCH_NAME="custom/${TARGET_TAG}-yufei"

if ! git -C "${CHECKOUT_DIR}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Checkout not found: ${CHECKOUT_DIR}"
  echo "Run prepare-fork.sh first."
  exit 1
fi

git -C "${CHECKOUT_DIR}" remote set-url origin "${FORK_URL}"
if git -C "${CHECKOUT_DIR}" remote get-url upstream >/dev/null 2>&1; then
  git -C "${CHECKOUT_DIR}" remote set-url upstream "${UPSTREAM_URL}"
else
  git -C "${CHECKOUT_DIR}" remote add upstream "${UPSTREAM_URL}"
fi

git -C "${CHECKOUT_DIR}" fetch --tags origin
git -C "${CHECKOUT_DIR}" fetch --tags upstream
git -C "${CHECKOUT_DIR}" checkout -B "${BRANCH_NAME}" "tags/${TARGET_TAG}"

"${APPLY_SCRIPT}" "${CHECKOUT_DIR}"

python3 - <<'PY' "${SNAPSHOT_DIR}/manifest.json" "${TARGET_TAG}"
import json
import sys
path = sys.argv[1]
target_tag = sys.argv[2]
with open(path, "r", encoding="utf-8") as fh:
    data = json.load(fh)
data["base_tag"] = target_tag
with open(path, "w", encoding="utf-8") as fh:
    json.dump(data, fh, indent=2, ensure_ascii=False)
    fh.write("\n")
PY

mkdir -p "${CHECKOUT_DIR}/docs/yufei-maintenance"
cp -R "${SNAPSHOT_DIR}/." "${CHECKOUT_DIR}/docs/yufei-maintenance/"

pushd "${CHECKOUT_DIR}/apps/codex-plus-manager" >/dev/null
npm ci
npm run build
popd >/dev/null

pushd "${CHECKOUT_DIR}" >/dev/null
cargo build --release -p codex-plus-launcher
cargo build --release -p codex-plus-manager
popd >/dev/null

echo
echo "Build complete."
echo "Launcher binary: ${CHECKOUT_DIR}/target/release/codex-plus-plus"
echo "Manager binary:  ${CHECKOUT_DIR}/target/release/codex-plus-plus-manager"

if [[ "${INSTALL_FLAG}" == "--install" ]]; then
  cp "${CHECKOUT_DIR}/target/release/codex-plus-plus" "/Applications/Codex++.app/Contents/MacOS/CodexPlusPlus"
  cp "${CHECKOUT_DIR}/target/release/codex-plus-plus-manager" "/Applications/Codex++ 管理工具.app/Contents/MacOS/CodexPlusPlusManager"
  codesign --force --deep --sign - "/Applications/Codex++.app"
  codesign --force --deep --sign - "/Applications/Codex++ 管理工具.app"
  echo
  echo "Installed and re-signed both apps."
fi

echo
echo "Review before commit:"
printf '  git -C %q status --short\n' "${CHECKOUT_DIR}"
printf '  git -C %q diff --stat\n' "${CHECKOUT_DIR}"
