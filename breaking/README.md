# EasyP Breaking Change Check Action

Runs `easyp breaking` against a Git branch, tag, or commit SHA and emits GitHub Actions `::error` annotations. Requires full Git history (`actions/checkout@v4` with `fetch-depth: 0`).

## Usage

```yaml
- uses: actions/checkout@v4
  with:
    fetch-depth: 0

- uses: easyp-tech/actions/breaking@v1
  with:
    version: v1.0.0
    directory: proto
    against: origin/${{ github.base_ref }}
```

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | `''` | EasyP release tag (empty reuses `easyp` on `PATH` or installs `latest`) |
| `directory` | `.` | Relative path passed to `--path` |
| `root` | `''` | Optional root directory passed to `--root` |
| `against` | `origin/main` | Git branch, tag, or SHA passed to `--against` |
| `config` | `''` | Optional policy config file (`--config` on v1, `--cfg` on v0) |
| `frozen` | `auto` | Pass `--frozen` on v1 (`auto`, `true`, `false`) |
| `working-directory` | `.` | Working directory where `easyp breaking` runs |
