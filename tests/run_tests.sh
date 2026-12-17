#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
INSTALLER="${REPO_ROOT}/bin/install-commit-template.sh"
SCOPE_LIB="${REPO_ROOT}/lib/scope_hints.sh"
TEST_TMP="$(mktemp -d)"
trap 'rm -rf "$TEST_TMP"' EXIT

# shellcheck source=../lib/scope_hints.sh
source "$SCOPE_LIB"

passed=0
failed=0

ok() {
  passed=$((passed + 1))
  printf 'ok - %s\n' "$1"
}

not_ok() {
  failed=$((failed + 1))
  printf 'not ok - %s\n' "$1" >&2
}

assert_contains() {
  local haystack="$1" needle="$2" label="$3"
  if [[ "$haystack" == *"$needle"* ]]; then
    ok "$label"
  else
    not_ok "$label"
    printf 'expected to find: %s\n' "$needle" >&2
  fi
}

assert_file() {
  local path="$1" label="$2"
  if [[ -f "$path" ]]; then
    ok "$label"
  else
    not_ok "$label"
    printf 'missing file: %s\n' "$path" >&2
  fi
}

assert_absent() {
  local path="$1" label="$2"
  if [[ ! -e "$path" ]]; then
    ok "$label"
  else
    not_ok "$label"
    printf 'unexpected path: %s\n' "$path" >&2
  fi
}

dry_target="$TEST_TMP/dry/.gitmessage"
dry_output="$("$INSTALLER" --target "$dry_target" --dry-run)"
assert_contains "$dry_output" "would install" "dry run reports the install"
assert_absent "$dry_target" "dry run leaves no target"

live_target="$TEST_TMP/live/.gitmessage"
"$INSTALLER" --target "$live_target" >/dev/null
assert_file "$live_target" "installer writes the target"
if cmp -s "${REPO_ROOT}/.gitmessage" "$live_target"; then
  ok "installed template matches the source"
else
  not_ok "installed template matches the source"
fi

second_output="$("$INSTALLER" --target "$live_target")"
assert_contains "$second_output" "already current" "second install is idempotent"

if scope_hints_validate webhook >/dev/null; then
  ok "known scope validates"
else
  not_ok "known scope validates"
fi

if scope_hints_validate unknown-scope >/dev/null 2>&1; then
  not_ok "unknown scope is rejected"
else
  ok "unknown scope is rejected"
fi

hints_output="$(scope_hints_print)"
assert_contains "$hints_output" "payload" "scope list includes payload"
assert_contains "$hints_output" "signing" "scope list includes signing"

printf '%s passed, %s failed\n' "$passed" "$failed"
if ((failed > 0)); then
  exit 1
fi
