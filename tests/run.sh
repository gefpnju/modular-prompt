#!/usr/bin/env bash
# Test harness for the modular prompt. Run from anywhere.

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
. "${ROOT}/prompt.sh"

FAILURES=0

fail() {
  printf 'not ok - %s\n' "$1" >&2
  FAILURES=$((FAILURES + 1))
}

pass() {
  printf 'ok - %s\n' "$1"
}

assert_equal() {
  local expected="$1"
  local actual="$2"
  local label="$3"
  if [ "${expected}" = "${actual}" ]; then
    pass "${label}"
  else
    fail "${label}: expected '${expected}', got '${actual}'"
  fi
}

assert_empty() {
  local actual="$1"
  local label="$2"
  if [ -z "${actual}" ]; then
    pass "${label}"
  else
    fail "${label}: expected empty, got '${actual}'"
  fi
}

# Config loader reads prompt.json.
assert_equal "true" "$(_sp_config_get show_git false)" "config reads boolean"
assert_equal '$' "$(_sp_config_get prompt_char '#')" "config reads prompt character"
assert_equal "fallback" "$(_sp_config_get missing_key fallback)" "config uses fallback for missing key"

# Exit segment hides success and shows failure by default.
assert_empty "$(_sp_exit_segment 0 true)" "exit segment hides zero"
assert_equal "[7]" "$(_sp_exit_segment 7 true)" "exit segment shows failure"
assert_equal "[0]" "$(_sp_exit_segment 0 false)" "exit segment can show zero"

# Build a prompt with a fixed git segment.
_sp_git_segment() {
  printf '(%s)' "test-branch"
}
_SP_SHOW_GIT=true
_SP_SHOW_EXIT=true
_SP_EXIT_ONLY_ON_ERROR=true
_SP_PROMPT_CHAR='$'
false
_sp_update_prompt
case "${PS1}" in
  *"test-branch"*) pass "prompt includes git segment" ;;
  *) fail "prompt includes git segment: ${PS1}" ;;
esac
case "${PS1}" in
  *"[1]"*) pass "prompt includes exit code" ;;
  *) fail "prompt includes exit code: ${PS1}" ;;
esac

if [ "${FAILURES}" -ne 0 ]; then
  printf '%s test(s) failed\n' "${FAILURES}" >&2
  exit 1
fi
printf 'all tests passed\n'
