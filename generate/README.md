# EasyP Generate Action

Runs `easyp generate` and optionally fails the job if committed generated files differ or new untracked files appear.

## Usage

```yaml
- uses: easyp-tech/actions/generate@v1
  with:
    version: v1.0.0
    check-path: gen
```

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | `''` | EasyP release tag (empty reuses `easyp` on `PATH` or installs `latest`) |
| `working-directory` | `.` | Working directory where `easyp generate` runs |
| `config` | `''` | Optional generation config file (`--config` on v1, `--cfg` on v0) |
| `project` | `''` | Space- or newline-separated project directories (`--project`, v1 only) |
| `all` | `false` | Select all generation projects below `working-directory` (`--all`, v1 only) |
| `frozen` | `auto` | Pass `--frozen` on v1 (`auto`, `true`, `false`) |
| `verify-clean` | `true` | Fail if `git diff` or untracked files exist under `check-path` |
| `check-path` | `.` | Path checked by `verify-clean` |
