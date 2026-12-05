# EasyP Lint Action

Runs `easyp lint` with JSON output parsed into GitHub Actions `::error` annotations. Works with both EasyP v1 (with or without `protobuf.mod`, with automatic `--frozen` when `protobuf.lock` exists) and EasyP v0.

## Usage

```yaml
- uses: easyp-tech/actions/lint@v1
  with:
    version: v1.0.0
    directory: proto
```

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | `''` | EasyP release tag (empty reuses `easyp` on `PATH` or installs `latest`) |
| `directory` | `.` | Relative path passed to `--path` |
| `root` | `''` | Optional root directory passed to `--root` |
| `config` | `''` | Optional policy config file (`--config` on v1, `--cfg` on v0) |
| `frozen` | `auto` | Pass `--frozen` on v1 (`auto`, `true`, `false`) |
| `working-directory` | `.` | Working directory where `easyp lint` runs |
