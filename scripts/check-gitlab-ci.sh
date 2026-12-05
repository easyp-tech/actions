#!/usr/bin/env bash
# Validate GitLab CI YAML syntax (remote template + GitLab 16+ components) and
# run an end-to-end containerized smoke test of the EasyP v1 commands against
# the latest stable EasyP v1 Docker image (falling back to nightly pre-GA).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FALLBACK_VERSION="v1.0.0-nightly.20261014.1"
if [ -n "${EASYP_TEST_VERSION:-}" ]; then
  EASYP_VERSION="${EASYP_TEST_VERSION}"
else
  LATEST_VERSION=$(sh "${ROOT_DIR}/scripts/resolve-easyp.sh" latest 2>/dev/null || true)
  case "${LATEST_VERSION}" in
    v1.*)
      if command -v docker >/dev/null 2>&1 && docker manifest inspect "ghcr.io/easyp-tech/easyp:${LATEST_VERSION}" >/dev/null 2>&1; then
        EASYP_VERSION="${LATEST_VERSION}"
      else
        EASYP_VERSION="${FALLBACK_VERSION}"
      fi
      ;;
    *)
      EASYP_VERSION="${FALLBACK_VERSION}"
      ;;
  esac
fi
EASYP_IMAGE="ghcr.io/easyp-tech/easyp:${EASYP_VERSION}"

echo "Validating GitLab CI YAML files..."
for f in "${ROOT_DIR}/gitlab/easyp.gitlab-ci.yml" "${ROOT_DIR}"/templates/*.yml; do
  ruby -ryaml -e 'YAML.load_stream(File.read(ARGV[0]))' "$f"
  echo "  YAML OK: ${f#${ROOT_DIR}/}"
done

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker is required to run the GitLab CI container smoke test" >&2
  exit 1
fi

TMPDIR_WORK=$(mktemp -d)
trap 'rm -rf "$TMPDIR_WORK"' EXIT

mkdir -p "${TMPDIR_WORK}/proto/demo/v1"

cat > "${TMPDIR_WORK}/protobuf.mod" <<'EOF'
module github.com/easyp-tech/gitlab-ci-smoke
roots proto
EOF

cat > "${TMPDIR_WORK}/protobuf.lock" <<'EOF'
version: 1
modules: []
EOF

cat > "${TMPDIR_WORK}/easyp.yaml" <<'EOF'
version: v1
linters:
  default: STANDARD
breaking:
  baseline: git:main
  categories: [FILE]
EOF

cat > "${TMPDIR_WORK}/easyp.gen.yaml" <<'EOF'
version: v1
plugins:
  - name: python
    out: gen/python
EOF

cat > "${TMPDIR_WORK}/proto/demo/v1/demo.proto" <<'EOF'
syntax = "proto3";

package demo.v1;

message PingRequest {
  string message = 1;
}

message PingResponse {
  string message = 1;
}

service DemoService {
  rpc Ping(PingRequest) returns (PingResponse);
}
EOF

echo "Running GitLab CI workflow commands inside ${EASYP_IMAGE}..."
docker run --rm \
  -u "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -v "${TMPDIR_WORK}:/workspace" \
  -w /workspace \
  --entrypoint /bin/sh \
  "${EASYP_IMAGE}" -eu -c '
    if ! command -v easyp >/dev/null 2>&1 && [ -x /easyp ]; then
      ln -sf /easyp /usr/local/bin/easyp 2>/dev/null || export PATH="/:${PATH}"
    fi
    easyp --version
    git config --global user.name "CI Smoke"
    git config --global user.email "ci@example.com"
    git config --global --add safe.directory /workspace
    git init -b main >/dev/null
    easyp generate --frozen
    git add .
    git commit -m "init baseline" >/dev/null
    git update-ref refs/remotes/origin/main HEAD

    # Mirror .easyp:validate-config, .easyp:lint, .easyp:breaking, .easyp:generate
    easyp validate-config --format text
    easyp mod download --frozen
    easyp lint --frozen --path=.
    easyp breaking --frozen --against=refs/remotes/origin/main --path=.
    easyp generate --frozen
    git diff --exit-code -- gen
    test -z "$(git ls-files --others --exclude-standard -- gen)"

    # Verify breaking detects a deleted field
    sed -i "/string message = 1;/d" proto/demo/v1/demo.proto
    if easyp breaking --frozen --against=refs/remotes/origin/main --path=. >/dev/null 2>&1; then
      echo "expected breaking change to fail" >&2
      exit 1
    fi
  '

echo "check-gitlab-ci.sh: PASS"
