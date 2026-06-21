# shellcheck shell=bash
# Source the modular prompt from a stable location.

SHELL_PROMPT_HOME="${SHELL_PROMPT_HOME:-${HOME}/.shell-prompt}"
if [ -r "${SHELL_PROMPT_HOME}/prompt.sh" ]; then
  # shellcheck source=/dev/null
  . "${SHELL_PROMPT_HOME}/prompt.sh"
fi
