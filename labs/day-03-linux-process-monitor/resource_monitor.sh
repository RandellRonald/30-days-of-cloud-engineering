#!/usr/bin/env bash
# Day 03: read-only resource snapshot for a local Linux machine.
set -euo pipefail
export LC_ALL=C

usage() {
  printf 'Usage: bash %s [--memory-warning 0-100] [--disk-warning 0-100]\n' "$0"
  printf 'Read Linux resource usage; warnings are informational (no services are changed).\n'
}
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
invalid() { usage >&2; exit 2; }
memory_warning=85
disk_warning=80
valid_threshold() { [[ "$1" =~ ^(0|[1-9][0-9]?|100)$ ]]; }

while (( $# )); do
  case "$1" in
    --help|-h) (( $# == 1 )) || invalid; usage; exit 0 ;;
    --memory-warning|--disk-warning)
      (( $# >= 2 )) && valid_threshold "$2" || invalid
      if [[ "$1" == --memory-warning ]]; then memory_warning=$2; else disk_warning=$2; fi
      shift 2 ;;
    *) invalid ;;
  esac
done

# Linux exposes kernel resource information via read-only procfs files.
read -r load1 load5 load15 _ < /proc/loadavg || fail 'cannot read load averages'
cores="$(getconf _NPROCESSORS_ONLN)" || fail 'cannot read online CPU count'
[[ "$cores" =~ ^[1-9][0-9]*$ ]] || fail 'invalid CPU count'
memory="$(awk '
  /^MemTotal:/ { total=$2 }
  /^MemAvailable:/ { available=$2 }
  END {
    if (total <= 0 || available == "" || available < 0 || available > total) exit 1
    printf "%d %d %d\n", total, available, int(100*(total-available)/total)
  }' /proc/meminfo)" || fail 'cannot calculate memory from MemTotal and MemAvailable'
read -r total available memory_pct <<< "$memory"
disk_pct="$(df --output=pcent -- . | awk 'NR==2 {gsub(/[%[:space:]]/,""); print}')" || fail 'cannot read current filesystem usage'
[[ "$disk_pct" =~ ^[0-9]+$ ]] || fail 'invalid filesystem percentage'
process="$(ps -p "$$" -o pid=,ppid=,stat=,comm=)" || fail 'cannot inspect monitor process'
init="$(ps -p 1 -o comm=)" || fail 'cannot inspect PID 1'

# No arguments, file contents or environment values from other processes.
printf 'CPU_LOGICAL=%s\n' "$cores"
printf 'LOAD_AVERAGES=%s %s %s\n' "$load1" "$load5" "$load15"
printf 'MEM_TOTAL_KIB=%s\nMEM_AVAILABLE_KIB=%s\nMEM_USED_PCT=%s\n' "$total" "$available" "$memory_pct"
printf 'DISK_USED_PCT=%s\n' "$disk_pct"
printf 'MONITOR_PROCESS=%s\n' "$process"
printf 'PID1_COMMAND=%s\n' "$init"

status() {
  local metric=$1 usage=$2 threshold=$3
  if (( usage >= threshold )); then
    printf '%s_STATUS=WARN (threshold=%s%%)\n' "$metric" "$threshold"
  else
    printf '%s_STATUS=OK (threshold=%s%%)\n' "$metric" "$threshold"
  fi
}
status MEMORY "$memory_pct" "$memory_warning"
status DISK "$disk_pct" "$disk_warning"

# WSL and containers may not run systemd. Never start or restart services.
if [[ "$init" == systemd ]] && command -v systemctl >/dev/null && command -v timeout >/dev/null; then
  system_state="$(timeout 3s systemctl is-system-running 2>/dev/null)" || true
  printf 'SYSTEMD_STATE=%s\n' "${system_state:-unknown}"
else
  printf 'SYSTEMD_STATE=unavailable (native systemd not detected or tools missing)\n'
fi
printf 'SNAPSHOT_COMPLETE\n'
