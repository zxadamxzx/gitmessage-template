#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SOURCE_TEMPLATE="${REPO_ROOT}/.gitmessage"
TARGET="${HOME}/.gitmessage"
DRY_RUN=0
SET_CONFIG=0

# shellcheck source=../lib/scope_hints.sh
source "${REPO_ROOT}/lib/scope_hints.sh"

usage() {
  cat <<'USAGE'
Usage: install-commit-template.sh [options]

Options:
  --target PATH       destination file (default: $HOME/.gitmessage)
  --dry-run           print actions without writing files
  --set-git-config    set the global commit.template Git setting
  -h, --help          show this help

The installer is idempotent: an unchanged target is left alone.
USAGE
}

while (($# > 0)); do
  case "$1" in
    --target)
      if (($# < 2)); then
        printf 'missing value for --target\n' >&2
        exit 2
      fi
      TARGET="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --set-git-config)
      SET_CONFIG=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ ! -f "$SOURCE_TEMPLATE" ]]; then
  printf 'template source missing: %s\n' "$SOURCE_TEMPLATE" >&2
  exit 1
fi

if [[ -d "$TARGET" ]]; then
  printf 'target is a directory: %s\n' "$TARGET" >&2
  exit 2
fi

if ((DRY_RUN == 1)); then
  printf 'would install %s -> %s\n' "$SOURCE_TEMPLATE" "$TARGET"
  if ((SET_CONFIG == 1)); then
    printf 'would set git commit.template to %s\n' "$TARGET"
  fi
  exit 0
fi

TARGET_DIR="$(dirname "$TARGET")"
if [[ ! -d "$TARGET_DIR" ]]; then
  mkdir -p "$TARGET_DIR"
fi

if [[ -f "$TARGET" ]] && cmp -s "$SOURCE_TEMPLATE" "$TARGET"; then
  printf 'template already current: %s\n' "$TARGET"
else
  cp "$SOURCE_TEMPLATE" "$TARGET"
  chmod 0644 "$TARGET"
  printf 'installed template: %s\n' "$TARGET"
fi

if ((SET_CONFIG == 1)); then
  if ! command -v git >/dev/null 2>&1; then
    printf 'git is required for --set-git-config\n' >&2
    exit 1
  fi
  git config --global commit.template "$TARGET"
  printf 'set git commit.template to %s\n' "$TARGET"
fi

printf '\nAvailable scopes:\n'
scope_hints_print
