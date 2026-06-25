#!/usr/bin/env bash
# Exit code segment for the modular prompt.

_sp_exit_segment() {
  local status="${1:-0}"
  local only_on_error="${2:-true}"

  if [ "${status}" -eq 0 ] && [ "${only_on_error}" = "true" ]; then
    return 0
  fi
  printf '[%s]' "${status}"
}
