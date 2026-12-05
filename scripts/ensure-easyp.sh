#!/usr/bin/env bash
# Ensure an easyp binary is available for a composite action step.
# If version is empty and easyp is already on PATH, prints nothing (caller uses PATH).
# Otherwise installs the requested version (or latest) and prints its POSIX bin directory.
set -euo pipefail

VERSION_INPUT="${1:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -z "$VERSION_INPUT" ] && command -v easyp >/dev/null 2>&1; then
  exit 0
fi

TARGET_VERSION="${VERSION_INPUT:-latest}"
TAG=""
OS=""
ARCH=""
EXT=""
BIN_DIR=""
while IFS='=' read -r k v; do
  case "$k" in
    tag) TAG="$v" ;;
    os) OS="$v" ;;
    arch) ARCH="$v" ;;
    ext) EXT="$v" ;;
    bin_dir) BIN_DIR="$v" ;;
  esac
done < <(bash "${SCRIPT_DIR}/resolve-easyp.sh" "$TARGET_VERSION")

bash "${SCRIPT_DIR}/install-easyp.sh" "$TAG" "$OS" "$ARCH" "$EXT" "$BIN_DIR"
printf '%s\n' "$BIN_DIR"
