# EasyP CI/CD Actions & Templates

Official GitHub Actions and GitLab CI templates for [EasyP](https://github.com/easyp-tech/easyp) — the Git-native Protocol Buffers toolkit.

## GitHub Actions

All actions run native SHA-256-verified EasyP binaries across **Linux, macOS, and Windows** (`amd64` and `arm64`) with zero Docker overhead and full access to runner Git credentials and local `protoc-gen-*` plugins.

| Action | Description |
|---|---|
| [`easyp-tech/actions/setup`](./setup) | Install and cache `easyp` and `easyp-mcp` on `PATH` |
| [`easyp-tech/actions/validate-config`](./validate-config) | Validate v1 `easyp.yaml`, `easyp.gen.yaml`, and `protobuf.mod` with annotations |
| [`easyp-tech/actions/lint`](./lint) | Run `easyp lint` (with `--frozen` and optional `protobuf.mod`) and emit annotations |
| [`easyp-tech/actions/breaking`](./breaking) | Run `easyp breaking` against a Git ref and emit annotations |
| [`easyp-tech/actions/generate`](./generate) | Run `easyp generate` and fail if committed generated files drifted |

### Quick Start (EasyP v1)

Pin `EASYP_VERSION` to a release tag (for example `v1.0.0`, or `v1.0.0-nightly.20261014.1` during pre-GA testing). Once `setup` runs, subsequent actions in the same job reuse the installed binary automatically:

```yaml
name: protobuf-ci

on:
  push:
    branches: [main]
  pull_request:

permissions:
  contents: read

env:
  EASYP_VERSION: v1.0.0   # or v1.0.0-nightly.20261014.1 before v1.0.0 GA

jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - uses: easyp-tech/actions/setup@v1
        with:
          version: ${{ env.EASYP_VERSION }}

      - uses: easyp-tech/actions/validate-config@v1

      - uses: easyp-tech/actions/lint@v1
        with:
          directory: proto

      - if: github.event_name == 'pull_request'
        uses: easyp-tech/actions/breaking@v1
        with:
          directory: proto
          against: origin/${{ github.base_ref }}

      - uses: easyp-tech/actions/generate@v1
        with:
          check-path: gen
```

Standalone single-step usage (`uses: easyp-tech/actions/lint@v1` without `setup`) is also supported: pass `version:` directly or omit it to use `latest`. Legacy EasyP `v0.x` repositories continue to work when pinning `version: v0.17.0`.

## GitLab CI

Include the reusable EasyP v1 job templates from any GitLab CE/EE or GitLab.com instance:

```yaml
include:
  - remote: 'https://easyp.tech/ci/gitlab.yml'

variables:
  EASYP_VERSION: "v1.0.0"   # or "v1.0.0-nightly.20261014.1" before v1.0.0 GA
  EASYP_PROTO_PATH: "proto"
  EASYP_GEN_CHECK_PATH: "gen"

stages: [validate]

proto:validate-config:
  stage: validate
  extends: .easyp:validate-config

proto:lint:
  stage: validate
  extends: .easyp:lint

proto:breaking:
  stage: validate
  extends: .easyp:breaking
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"

proto:generate:
  stage: validate
  extends: .easyp:generate
```

See [`gitlab/README.md`](./gitlab/README.md) for all variables, custom SDK images, and the GitLab 16+ CI/CD Component files in [`templates/`](./templates).

## License

Apache-2.0 — see [LICENSE](LICENSE).
