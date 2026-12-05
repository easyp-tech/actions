#!/usr/bin/env bash
# Shared helper functions sourced by EasyP composite actions.

easyp_is_v1() {
  local help_out
  help_out=$(easyp lint --help 2>&1 || true)
  grep -qE -- '(^|[[:space:]])--config([[:space:]=]|$)' <<<"$help_out"
}

easyp_find_upwards() {
  local filename="$1"
  local start_dir="${2:-$PWD}"
  local stop_dir="${GITHUB_WORKSPACE:-/}"

  local cur
  cur="$(cd "$start_dir" && pwd)"
  local stop
  stop="$(cd "$stop_dir" 2>/dev/null && pwd || printf '/')"

  while true; do
    if [ -f "${cur}/${filename}" ]; then
      printf '%s\n' "${cur}/${filename}"
      return 0
    fi
    if [ "$cur" = "$stop" ] || [ "$cur" = "/" ]; then
      return 1
    fi
    cur="$(dirname "$cur")"
  done
}

easyp_has_protobuf_mod() {
  easyp_find_upwards "protobuf.mod" "${1:-$PWD}" >/dev/null 2>&1
}

easyp_resolve_frozen_flag() {
  local frozen_input="${1:-auto}"
  local workdir="${2:-$PWD}"

  if ! easyp_is_v1; then
    return 0
  fi

  case "$frozen_input" in
    true | 1 | yes)
      printf '%s' "--frozen"
      ;;
    false | 0 | no)
      ;;
    auto | "")
      if easyp_find_upwards "protobuf.lock" "$workdir" >/dev/null 2>&1; then
        printf '%s' "--frozen"
      fi
      ;;
    *)
      echo "error: invalid frozen value '${frozen_input}'; expected auto, true, or false" >&2
      return 1
      ;;
  esac
}

easyp_mod_download() {
  local is_v1="$1"
  local frozen_flag="$2"
  local cfg_path="$3"

  if [ "$is_v1" -eq 1 ]; then
    if easyp_has_protobuf_mod "$PWD"; then
      if [ -n "$frozen_flag" ]; then
        easyp mod download "$frozen_flag"
      else
        easyp mod download
      fi
    else
      echo "Skipping easyp mod download (no protobuf.mod found)"
    fi
  else
    if [ -n "$cfg_path" ]; then
      easyp "--cfg=${cfg_path}" mod download
    else
      easyp mod download
    fi
  fi
}

easyp_emit_json_annotations() {
  local stdout_file="$1"
  if command -v jq >/dev/null 2>&1; then
    jq -r '"::error file=\(.Path),line=\(.Position.Line // 1),col=\(.Position.Column // 1),title=\(.RuleName)::\(.Message)"' < "$stdout_file"
  else
    cat "$stdout_file"
  fi
}
