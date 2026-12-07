# EasyP GitLab CI Templates & Components

Two integration formats are maintained here:

1. **Universal `include: remote:` template (`gitlab/easyp.gitlab-ci.yml`)** — served at `https://easyp.tech/ci/gitlab.yml` and compatible with any GitLab CE/EE or GitLab.com instance.
2. **GitLab 16+ CI/CD Components (`../templates/*.yml`)** — mirror this repository to your GitLab instance (or GitLab.com) and reference `include: - component: $CI_SERVER_FQDN/<group>/actions/pipeline@<tag>`.

## Remote Include Example

```yaml
include:
  - remote: 'https://easyp.tech/ci/gitlab.yml'

variables:
  EASYP_VERSION: "v1.0.1"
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

## Custom Runner Images (Local `protoc-gen-*` Plugins)

Override `image:` on `.easyp:generate` (for example `golang:1.26`) when running local plugins. The `before_script` checks whether `easyp` is installed and automatically installs `EASYP_VERSION` via `https://easyp.tech/install.sh` with SHA-256 verification when missing.

## Variables

| Variable | Default | Description |
|---|---|---|
| `EASYP_VERSION` | `latest` | EasyP release tag (pin e.g. `v1.0.1`) |
| `EASYP_IMAGE` | `ghcr.io/easyp-tech/easyp:${EASYP_VERSION}` | Container image used by `.easyp:base` |
| `EASYP_FROZEN` | `true` | Pass `--frozen` whenever `protobuf.lock` is present |
| `EASYP_PROTO_PATH` | `.` | Passed to `--path` on `lint` and `breaking` |
| `EASYP_PROTO_ROOT` | `''` | Optional `--root` directory |
| `EASYP_CONFIG` | `''` | Optional `--config` path for `validate-config`, `lint`, `breaking` |
| `EASYP_AGAINST` | `''` | Override `--against` ref (defaults to MR target or default branch) |
| `EASYP_GEN_CONFIG` | `''` | Optional `--config` for `generate` |
| `EASYP_GEN_PROJECT` | `''` | Space-separated `--project` paths for `generate` |
| `EASYP_GEN_ALL` | `false` | Pass `--all` to `generate` |
| `EASYP_GEN_VERIFY_CLEAN` | `true` | Fail if generated output differs from Git |
| `EASYP_GEN_CHECK_PATH` | `.` | Path checked for clean generated output |

## GitLab 16+ CI/CD Catalog Mirror

The repository root includes `.gitlab-ci.yml` (smoke tests + `release-cli` catalog publishing job on SemVer tags `vX.Y.Z`) and `.github/workflows/sync-gitlab.yml` for automated mirroring from GitHub. To publish components on GitLab.com or a self-hosted GitLab instance:

1. Create the mirror project (e.g. `gitlab.com/easyp-tech/actions`) and enable **Settings → General → Visibility → CI/CD Catalog project**.
2. Add a GitLab Project Access Token with `write_repository` scope as GitHub Actions secret `GITLAB_TOKEN` (and optionally `vars.GITLAB_MIRROR_REPO` for self-hosted GitLab).
3. Run the `sync-gitlab` workflow or push a SemVer tag `vX.Y.Z`.
