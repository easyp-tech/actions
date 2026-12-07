# EasyP Validate Config Action

Validates EasyP v1 configuration files (`easyp.yaml`, `easyp.gen.yaml`, `protobuf.mod`, and `*.easyp*.yaml` profiles) and emits GitHub Actions annotations.

## Usage

```yaml
- uses: easyp-tech/actions/validate-config@v1
  with:
    version: v1.0.1
```

## Inputs

| Input | Default | Description |
|---|---|---|
| `version` | `''` | EasyP release tag (empty reuses `easyp` from `setup` on `PATH` or installs `latest`) |
| `working-directory` | `.` | Working directory where `easyp validate-config` runs |
| `config` | `''` | Optional single config file or subdirectory to validate |
