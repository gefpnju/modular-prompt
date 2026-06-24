#!/usr/bin/env bash
# Git branch segment for the modular prompt.

_sp_git_segment() {
  local dirty_marker="${1:-*}"
  local branch=""
  local dirty=""

  if ! git -C "${PWD}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    return 0
  fi

  branch="$(git -C "${PWD}" branch --show-current 2>/dev/null)"
  if [ -z "${branch}" ]; then
    branch="$(git -C "${PWD}" rev-parse --short HEAD 2>/dev/null)"
  fi
  if [ -z "${branch}" ]; then
    return 0
  fi

  dirty="$(git -C "${PWD}" status --porcelain 2>/dev/null)"
  if [ -n "${dirty}" ]; then
    branch="${branch}${dirty_marker}"
  fi
  printf '(%s)' "${branch}"
}
