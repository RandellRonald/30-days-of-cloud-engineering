#!/usr/bin/env bash
# Day 01: safe filesystem practice in an isolated temporary directory.
set -euo pipefail

usage() {
  printf 'Usage: bash %s [--keep]\n' "$0"
  printf 'Create, inspect, and optionally keep a disposable filesystem lab.\n'
}

keep=false
case "${1:-}" in
  '') ;;
  --keep) keep=true ;;
  --help|-h) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac
if (( $# > 1 )); then usage >&2; exit 2; fi

workspace="$(mktemp -d "${TMPDIR:-/tmp}/cloud-day01.XXXXXXXX")"
cleanup() {
  if [[ "$keep" == false ]]; then
    rm -rf -- "$workspace"
    printf 'CLEANUP_OK\n'
  fi
}
trap cleanup EXIT

mkdir -p -- "$workspace/project/config" "$workspace/project/logs"
printf 'APP_ENV=development\n' > "$workspace/project/config/example.env"
printf 'Cloud engineering Linux lab\n' > "$workspace/project/README.txt"
cp -- "$workspace/project/README.txt" "$workspace/project/README.copy.txt"
mv -- "$workspace/project/README.copy.txt" "$workspace/project/logs/copied-note.txt"

[[ -f "$workspace/project/config/example.env" ]]
[[ -f "$workspace/project/logs/copied-note.txt" ]]
[[ "$(cat "$workspace/project/logs/copied-note.txt")" == 'Cloud engineering Linux lab' ]]

printf 'CURRENT_DIRECTORY=%s\n' "$(pwd)"
printf 'WORKSPACE=%s\n' "$workspace"
printf 'FILES:\n'
find "$workspace/project" -type f -print | sort
printf 'FILE_CHECKS_PASSED\n'
if [[ "$keep" == true ]]; then
  printf 'KEPT_WORKSPACE=%s\n' "$workspace"
  printf 'Remove it manually after practice: rm -ri -- %q\n' "$workspace"
fi
