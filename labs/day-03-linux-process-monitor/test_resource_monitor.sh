#!/usr/bin/env bash
set -euo pipefail
umask 077
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
lab="$script_dir/resource_monitor.sh"
root="$(mktemp -d "${TMPDIR:-/tmp}/cloud-day03-test.XXXXXXXX")"
trap 'rm -rf -- "$root"' EXIT
cd "$root"
printf 'unchanged\n' > sentinel
before="$(stat -c '%a' sentinel)"
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
field() { sed -n "s/^$1=//p" <<< "$output"; }

output="$(bash "$lab")"
[[ "$(field CPU_LOGICAL)" =~ ^[1-9][0-9]*$ ]] || fail CPU
[[ "$(field LOAD_AVERAGES)" =~ ^[0-9]+\.[0-9]+\ [0-9]+\.[0-9]+\ [0-9]+\.[0-9]+$ ]] || fail load
[[ "$output" == *SNAPSHOT_COMPLETE ]] || fail completion
printf 'PASS: actual CPU count and load snapshot\n'

total="$(field MEM_TOTAL_KIB)"
available="$(field MEM_AVAILABLE_KIB)"
used="$(field MEM_USED_PCT)"
disk="$(field DISK_USED_PCT)"
[[ "$total" =~ ^[1-9][0-9]*$ && "$available" =~ ^[0-9]+$ && "$used" =~ ^[0-9]+$ && "$disk" =~ ^[0-9]+$ ]] || fail resource
(( available <= total && used == 100*(total-available)/total )) || fail memory_calculation
printf 'PASS: real memory arithmetic and disk percentage\n'

[[ "$(field MONITOR_PROCESS)" =~ ^[[:space:]]*[0-9]+[[:space:]]+[0-9]+[[:space:]]+[^[:space:]]+[[:space:]]+[^[:space:]]+ ]] || fail process
[[ -n "$(field PID1_COMMAND)" && -n "$(field SYSTEMD_STATE)" ]] || fail init
printf 'PASS: process and service-manager detection\n'

# A zero threshold deterministically exercises warning behavior.
output="$(bash "$lab" --memory-warning 0 --disk-warning 0)"
[[ "$(field MEMORY_STATUS)" == 'WARN (threshold=0%)' && "$(field DISK_STATUS)" == 'WARN (threshold=0%)' ]] || fail warning
output="$(bash "$lab" --memory-warning 100 --disk-warning 100)"
for metric in MEM_USED_PCT DISK_USED_PCT; do
  value="$(field "$metric")"
  if [[ "$metric" == MEM_USED_PCT ]]; then label=MEMORY_STATUS; else label=DISK_STATUS; fi
  if (( value >= 100 )); then expected=WARN; else expected=OK; fi
  [[ "$(field "$label")" == "$expected (threshold=100%)" ]] || fail threshold
done
printf 'PASS: boundary thresholds and consistent status\n'

[[ "$(bash "$lab" --help)" == Usage:* ]] || fail help
for arg in -1 101 1.5 08 ''; do
  if bash "$lab" --memory-warning "$arg" >/dev/null 2>&1; then fail invalid; else [[ $? == 2 ]] || fail exit_code; fi
done
if bash "$lab" --disk-warning >/dev/null 2>&1; then fail missing; else [[ $? == 2 ]] || fail exit_code; fi
if bash "$lab" --unknown >/dev/null 2>&1; then fail unknown; else [[ $? == 2 ]] || fail exit_code; fi
printf 'PASS: help and invalid argument handling\n'

[[ "$(cat sentinel)" == unchanged && "$(stat -c '%a' sentinel)" == "$before" ]] || fail sentinel
[[ "$(find . -mindepth 1 -maxdepth 1 -printf '%f\n')" == sentinel ]] || fail unexpected_file
printf 'PASS: read-only run; no workspace files changed or created\n'
