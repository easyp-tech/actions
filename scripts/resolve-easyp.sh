#!/usr/bin/env bash
# Resolve EasyP release tag, runner platform, and cache/install paths.
# Usage: resolve-easyp.sh [version]
# Emits key=value pairs to stdout (suitable for appending to $GITHUB_OUTPUT).
set -euo pipefail

RAW_VERSION="${1:-latest}"
BASE_URL="${EASYP_RELEASE_BASE_URL:-https://github.com/easyp-tech/easyp/releases}"

if [ -z "$RAW_VERSION" ] || [ "$RAW_VERSION" = "latest" ]; then
  EFFECTIVE_URL=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "${BASE_URL}/latest")
  EFFECTIVE_URL="${EFFECTIVE_URL%%\?*}"
  EFFECTIVE_URL="${EFFECTIVE_URL%/}"
  case "$EFFECTIVE_URL" in
    */tag/*) TAG="${EFFECTIVE_URL##*/tag/}" ;;
    *)
      echo "error: could not resolve latest tag from ${EFFECTIVE_URL}" >&2
      exit 1
      ;;
  esac
else
  case "$RAW_VERSION" in
    v*) TAG="$RAW_VERSION" ;;
    *) TAG="v${RAW_VERSION}" ;;
  esac
fi

VERSION="${TAG#v}"

UNAME_S="${EASYP_UNAME_S:-$(uname -s)}"
case "$UNAME_S" in
  Darwin*) OS="darwin" ;;
  Linux*) OS="linux" ;;
  MINGW* | MSYS* | CYGWIN*) OS="windows" ;;
  *)
    echo "error: unsupported OS: ${UNAME_S}" >&2
    exit 1
    ;;
esac

UNAME_M="${EASYP_UNAME_M:-$(uname -m)}"
case "$UNAME_M" in
  x86_64 | amd64) ARCH="amd64" ;;
  arm64 | aarch64) ARCH="arm64" ;;
  armv6*) ARCH="armv6" ;;
  armv7* | arm*) ARCH="armv7" ;;
  *)
    echo "error: unsupported architecture: ${UNAME_M}" >&2
    exit 1
    ;;
esac

case "${OS}/${ARCH}" in
  darwin/amd64 | darwin/arm64 | linux/amd64 | linux/arm64 | linux/armv6 | linux/armv7 | windows/amd64 | windows/arm64) ;;
  *)
    echo "error: unsupported platform combination: ${OS}/${ARCH}" >&2
    exit 1
    ;;
esac

if [ "$OS" = "windows" ]; then
  EXT="zip"
  EXE=".exe"
  if command -v cygpath >/dev/null 2>&1; then
    POSIX_TEMP=$(cygpath -u "${RUNNER_TEMP:-/tmp}")
  else
    POSIX_TEMP="${RUNNER_TEMP:-/tmp}"
  fi
  BIN_DIR_POSIX="${POSIX_TEMP%/}/easyp-bin/${TAG}-${OS}-${ARCH}"
  if command -v cygpath >/dev/null 2>&1; then
    BIN_DIR_NATIVE=$(cygpath -w "$BIN_DIR_POSIX")
  else
    BIN_DIR_NATIVE="$BIN_DIR_POSIX"
  fi
else
  EXT="tar.gz"
  EXE=""
  POSIX_TEMP="${RUNNER_TEMP:-/tmp}"
  BIN_DIR_POSIX="${POSIX_TEMP%/}/easyp-bin/${TAG}-${OS}-${ARCH}"
  BIN_DIR_NATIVE="$BIN_DIR_POSIX"
fi

printf 'tag=%s\n' "$TAG"
printf 'version=%s\n' "$VERSION"
printf 'os=%s\n' "$OS"
printf 'arch=%s\n' "$ARCH"
printf 'ext=%s\n' "$EXT"
printf 'exe=%s\n' "$EXE"
printf 'bin_dir=%s\n' "$BIN_DIR_POSIX"
printf 'native_dir=%s\n' "$BIN_DIR_NATIVE"
