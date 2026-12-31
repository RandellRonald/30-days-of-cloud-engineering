#!/usr/bin/env bash
# Local smoke and cleanup checks for the day 01 reference script.
set -euo pipefail
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
output="$(bash "$script_dir/filesystem_lab.sh")"
printf '%s\n' "$output" | grep -q '^FILE_CHECKS_PASSED$'
printf '%s\n' "$output" | grep -q '^CLEANUP_OK$'
workspace="$(printf '%s\n' "$output" | sed -n 's/^WORKSPACE=//p')"
[[ -n "$workspace" && ! -e "$workspace" ]]
help="$(bash "$script_dir/filesystem_lab.sh" --help)"
[[ "$help" == Usage:* ]]
if bash "$script_dir/filesystem_lab.sh" --bad >/dev/null 2>&1; then
  printf 'Unexpected success for invalid argument\n' >&2
  exit 1
fi
printf 'PASS: basic run, cleanup, help and invalid argument\n'
