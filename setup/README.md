# EasyP Setup Action

Installs `easyp` (and `easyp-mcp` on v1 releases) from GitHub Releases with SHA-256 checksum verification, caches the binary across workflow runs, and adds it to `PATH` on Linux, macOS, and Windows.

## Usage

```yaml
- uses: easyp-tech/actions/setup@v1
  with:
    version: v1.0.0
```

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | `latest` | Release tag (`v1.0.0`, `v1.0.0-nightly.20261014.1`, `v0.17.0`, or `latest`) |
| `cache` | `true` | Cache the installed binary directory with `actions/cache@v4` |

## Outputs

| Output | Description |
|---|---|
| `version` | Resolved release tag |
| `cache-hit` | `true` when restored from GitHub Actions cache |
