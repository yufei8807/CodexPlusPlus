#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
WORK_ROOT="${REPO_ROOT}"
if [[ -f "${WORK_ROOT}/target/release/codex-plus-plus" ]]; then
  BUILD_PROFILE="release"
else
  BUILD_PROFILE="debug"
fi
LAUNCHER_SRC="${WORK_ROOT}/target/${BUILD_PROFILE}/codex-plus-plus"
MANAGER_SRC="${WORK_ROOT}/target/${BUILD_PROFILE}/codex-plus-plus-manager"
LAUNCHER_DST="/Applications/Codex++.app/Contents/MacOS/CodexPlusPlus"
MANAGER_DST="/Applications/Codex++ 管理工具.app/Contents/MacOS/CodexPlusPlusManager"

if [[ ! -f "${LAUNCHER_SRC}" ]]; then
  echo "Missing launcher build: ${LAUNCHER_SRC}"
  exit 1
fi

if [[ ! -f "${MANAGER_SRC}" ]]; then
  echo "Missing manager build: ${MANAGER_SRC}"
  exit 1
fi

echo "Installing Codex++ launcher..."
cp "${LAUNCHER_SRC}" "${LAUNCHER_DST}"

echo "Installing Codex++ manager..."
cp "${MANAGER_SRC}" "${MANAGER_DST}"

echo "Re-signing apps..."
codesign --force --deep --sign - "/Applications/Codex++.app"
codesign --force --deep --sign - "/Applications/Codex++ 管理工具.app"

echo
echo "Verifying launcher markers..."
if command -v rg >/dev/null 2>&1; then
  strings "${LAUNCHER_DST}" | rg "launcher.proxy_configuration|launchProxyEnabled|HTTP_PROXY"
else
  strings "${LAUNCHER_DST}" | grep -E "launcher.proxy_configuration|launchProxyEnabled|HTTP_PROXY"
fi

echo
echo "Installed hashes:"
shasum -a 256 "${LAUNCHER_DST}" "${MANAGER_DST}"

echo
echo "Done. Fully quit Codex++ and launch it again, then check:"
if command -v rg >/dev/null 2>&1; then
  echo "  rg -n 'launcher.proxy_configuration' \"\$HOME/.codex-session-delete/codex-plus.log\" | tail -n 5"
else
  echo "  grep -n 'launcher.proxy_configuration' \"\$HOME/.codex-session-delete/codex-plus.log\" | tail -n 5"
fi
