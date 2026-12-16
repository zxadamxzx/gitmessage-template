#!/usr/bin/env bash
# shellcheck shell=bash

scope_hints_file() {
  local script_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  printf '%s\n' "${script_dir}/../config/scopes.txt"
}

scope_hints_print() {
  local file scope description
  file="$(scope_hints_file)"
  if [[ ! -f "$file" ]]; then
    printf 'scope file not found: %s\n' "$file" >&2
    return 1
  fi
  while IFS=: read -r scope description; do
    if [[ -z "$scope" || "$scope" == "#"* ]]; then
      continue
    fi
    printf '%-10s %s\n' "$scope" "$description"
  done < "$file"
}

scope_hints_validate() {
  local wanted="$1"
  local file name
  file="$(scope_hints_file)"
  if [[ ! -f "$file" ]]; then
    printf 'scope file not found: %s\n' "$file" >&2
    return 1
  fi
  while IFS=: read -r name _; do
    if [[ -z "$name" || "$name" == "#"* ]]; then
      continue
    fi
    if [[ "$name" == "$wanted" ]]; then
      printf '%s\n' "$wanted"
      return 0
    fi
  done < "$file"
  printf 'unknown scope: %s\n' "$wanted" >&2
  return 1
}
