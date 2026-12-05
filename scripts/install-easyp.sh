#!/usr/bin/env bash
# Download, SHA-256 verify, and install easyp (and easyp-mcp when bundled) into bin_dir.
# Usage: install-easyp.sh <tag> <os> <arch> <ext> <bin_dir>
set -euo pipefail

TAG="$1"
OS="$2"
ARCH="$3"
EXT="$4"
BIN_DIR="$5"

VERSION="${TAG#v}"
BASE_URL="${EASYP_RELEASE_BASE_URL:-https://github.com/easyp-tech/easyp/releases}"

EXE=""
if [ "$OS" = "windows" ]; then
  EXE=".exe"
fi

if [ -x "${BIN_DIR}/easyp${EXE}" ]; then
  echo "Using cached easyp ${TAG} from ${BIN_DIR}" >&2
  exit 0
fi

sha256_file() {
  local f="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$f" | awk '{print tolower($1)}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$f" | awk '{print tolower($1)}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$f" | awk '{print tolower($NF)}'
  else
    echo "error: no SHA-256 tool found (sha256sum, shasum, or openssl)" >&2
    exit 1
  fi
}

STEM="easyp-${VERSION}-${OS}-${ARCH}"
ARCHIVE="${STEM}.${EXT}"
CHECKSUMS="easyp-${VERSION}-checksums.txt"

TMPDIR_WORK=$(mktemp -d)
trap 'rm -rf "$TMPDIR_WORK"' EXIT

ARCHIVE_PATH="${TMPDIR_WORK}/${ARCHIVE}"
CHECKSUMS_PATH="${TMPDIR_WORK}/${CHECKSUMS}"

echo "Downloading easyp ${TAG} (${OS}/${ARCH})..." >&2
curl -fsSL --retry 3 --retry-delay 2 -o "$ARCHIVE_PATH" "${BASE_URL}/download/${TAG}/${ARCHIVE}"
curl -fsSL --retry 3 --retry-delay 2 -o "$CHECKSUMS_PATH" "${BASE_URL}/download/${TAG}/${CHECKSUMS}"

EXPECTED=$(awk -v f="$ARCHIVE" '
  {
    name = $2
    sub(/^\*/, "", name)
    sub(/^\.\//, "", name)
    if (name == f) {
      print tolower($1)
      exit
    }
  }
' "$CHECKSUMS_PATH")

if [ -z "$EXPECTED" ]; then
  echo "error: checksum entry for ${ARCHIVE} not found in ${CHECKSUMS}" >&2
  exit 1
fi

ACTUAL=$(sha256_file "$ARCHIVE_PATH")
if [ "$ACTUAL" != "$EXPECTED" ]; then
  echo "error: SHA-256 mismatch for ${ARCHIVE}: expected ${EXPECTED}, got ${ACTUAL}" >&2
  exit 1
fi

UNPACK_DIR="${TMPDIR_WORK}/unpack"
mkdir -p "$UNPACK_DIR"
if [ "$EXT" = "zip" ]; then
  unzip -q "$ARCHIVE_PATH" -d "$UNPACK_DIR"
else
  tar -xzf "$ARCHIVE_PATH" -C "$UNPACK_DIR"
fi

SRC_DIR="${UNPACK_DIR}/${STEM}"
if [ ! -f "${SRC_DIR}/easyp${EXE}" ] && [ -f "${UNPACK_DIR}/easyp${EXE}" ]; then
  SRC_DIR="$UNPACK_DIR"
fi

if [ ! -f "${SRC_DIR}/easyp${EXE}" ]; then
  echo "error: easyp${EXE} not found inside ${ARCHIVE}" >&2
  exit 1
fi

mkdir -p "$BIN_DIR"
cp "${SRC_DIR}/easyp${EXE}" "${BIN_DIR}/easyp${EXE}"
chmod 0755 "${BIN_DIR}/easyp${EXE}"

if [ -f "${SRC_DIR}/easyp-mcp${EXE}" ]; then
  cp "${SRC_DIR}/easyp-mcp${EXE}" "${BIN_DIR}/easyp-mcp${EXE}"
  chmod 0755 "${BIN_DIR}/easyp-mcp${EXE}"
fi

echo "Installed easyp ${TAG} to ${BIN_DIR}" >&2
