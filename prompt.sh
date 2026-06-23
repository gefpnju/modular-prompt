#!/usr/bin/env bash
# Modular prompt entry point. Source this file from .bashrc.

_SP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_SP_CONFIG="${SHELL_PROMPT_CONFIG:-${_SP_ROOT}/prompt.json}"

# shellcheck source=segments/git.sh
. "${_SP_ROOT}/segments/git.sh"
# shellcheck source=segments/exit.sh
. "${_SP_ROOT}/segments/exit.sh"

_sp_config_get() {
  local key="${1:?key required}"
  local fallback="${2:-}"
  if [ ! -r "${_SP_CONFIG}" ]; then
    printf '%s\n' "${fallback}"
    return 0
  fi
  python3 - "${_SP_CONFIG}" "${key}" "${fallback}" <<'PY'
import json
import sys

path, key, fallback = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    with open(path, encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, json.JSONDecodeError):
    print(fallback)
    raise SystemExit(0)

value = data.get(key, fallback)
if isinstance(value, bool):
    print("true" if value else "false")
elif isinstance(value, (str, int, float)):
    print(value)
else:
    print(fallback)
PY
}

_sp_is_true() {
  [ "${1:-}" = "true" ]
}

_SP_SHOW_GIT="$(_sp_config_get show_git true)"
_SP_SHOW_EXIT="$(_sp_config_get show_exit true)"
_SP_EXIT_ONLY_ON_ERROR="$(_sp_config_get exit_only_on_error true)"
_SP_PROMPT_CHAR="$(_sp_config_get prompt_char '$')"
_SP_GIT_DIRTY_MARKER="$(_sp_config_get git_dirty_marker '*')"

_sp_update_prompt() {
  local status=$?
  local branch=""
  local exit_part=""
  local prefix='\w'

  if _sp_is_true "${_SP_SHOW_GIT}"; then
    branch="$(_sp_git_segment "${_SP_GIT_DIRTY_MARKER}")"
  fi
  if _sp_is_true "${_SP_SHOW_EXIT}"; then
    exit_part="$(_sp_exit_segment "${status}" "${_SP_EXIT_ONLY_ON_ERROR}")"
  fi

  PS1="${prefix}"
  if [ -n "${branch}" ]; then
    PS1="${PS1} ${branch}"
  fi
  if [ -n "${exit_part}" ]; then
    PS1="${PS1} ${exit_part}"
  fi
  PS1="${PS1} ${_SP_PROMPT_CHAR} "
}

PROMPT_COMMAND="_sp_update_prompt"
_sp_update_prompt
