#!/usr/bin/env bash
# Read-only Linux Server Health Monitor. No process/service mutations.
set -euo pipefail
export LC_ALL=C

usage() {
  printf 'Usage: bash %s [--json] [--cpu-warning 0-100] [--memory-warning 0-100] [--disk-warning 0-100] [--top 1-20] [--service UNIT]\n' "$0"
  printf 'Sample Linux resource usage; warnings are informational. JSON requires Python 3.\n'
}
fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
invalid() { printf 'ERROR: invalid argument\n' >&2; usage >&2; exit 2; }
cpu_warning=85
memory_warning=85
disk_warning=80
top_count=5
json=false
service=''
valid_threshold() { [[ "$1" =~ ^(0|[1-9][0-9]?|100)$ ]]; }

while (( $# )); do
  case "$1" in
    --help|-h) (( $# == 1 )) || invalid; usage; exit 0 ;;
    --json) json=true; shift ;;
    --cpu-warning|--memory-warning|--disk-warning)
      if (( $# < 2 )) || ! valid_threshold "$2"; then invalid; fi
      case "$1" in
        --cpu-warning) cpu_warning=$2 ;;
        --memory-warning) memory_warning=$2 ;;
        --disk-warning) disk_warning=$2 ;;
      esac
      shift 2 ;;
    --top)
      if (( $# < 2 )) || [[ ! "$2" =~ ^([1-9]|1[0-9]|20)$ ]]; then invalid; fi
      top_count=$2; shift 2 ;;
    --service)
      if (( $# < 2 )) || [[ ! "$2" =~ ^[[:alnum:]_][[:alnum:]_.@:-]*$ || ${#2} -gt 128 ]]; then invalid; fi
      service=$2; shift 2 ;;
    *) invalid ;;
  esac
done

[[ "$(uname -s)" == Linux ]] || fail 'Linux is required (use Ubuntu or WSL2)'
for cmd in awk df ps getconf sleep; do command -v "$cmd" >/dev/null || fail "missing required command: $cmd"; done
if [[ "$json" == true ]]; then command -v python3 >/dev/null || fail 'Python 3 is required for JSON output'; fi

# CPU utilization: two aggregate counter readings one second apart.
# guest/guest_nice are already accounted for in user/nice.
cpu_counters() {
  awk '$1=="cpu" {
    for (i=2;i<=9;i++) if ($i !~ /^[0-9]+$/) exit 1
    printf "%.0f %.0f\n", $2+$3+$4+$5+$6+$7+$8+$9, $5+$6
    found=1; exit
  } END {if (!found) exit 1}' /proc/stat
}
first="$(cpu_counters)" || fail 'cannot sample /proc/stat'
read -r cpu_total1 cpu_idle1 <<< "$first"
sleep 1
second="$(cpu_counters)" || fail 'cannot resample /proc/stat'
read -r cpu_total2 cpu_idle2 <<< "$second"
delta=$((cpu_total2-cpu_total1))
idle=$((cpu_idle2-cpu_idle1))
(( delta > 0 && idle >= 0 && idle <= delta )) || fail 'CPU counter sample invalid; retry'
cpu_pct=$(( 100*(delta-idle)/delta ))

read -r load1 load5 load15 _ < /proc/loadavg || fail 'cannot read load averages'
for load in "$load1" "$load5" "$load15"; do [[ "$load" =~ ^[0-9]+\.[0-9]+$ ]] || fail 'invalid load average'; done
cores="$(getconf _NPROCESSORS_ONLN)" || fail 'cannot read online CPU count'
[[ "$cores" =~ ^[1-9][0-9]*$ ]] || fail 'invalid CPU count'
read -r up _ < /proc/uptime || fail 'cannot read uptime'
[[ "$up" =~ ^[0-9]+\.[0-9]+$ ]] || fail 'invalid uptime'
uptime_seconds=${up%%.*}
memory="$(awk '
  /^MemTotal:/ { total=$2 }
  /^MemAvailable:/ { available=$2 }
  END {
    if (total <= 0 || available == "" || available < 0 || available > total) exit 1
    printf "%.0f %.0f %d\n", total, available, int(100*(total-available)/total)
  }' /proc/meminfo)" || fail 'cannot calculate memory from MemTotal and MemAvailable'
read -r total available memory_pct <<< "$memory"
disk_pct="$(df --output=pcent -- . | awk 'NR==2 {gsub(/[%[:space:]]/,""); print}')" || fail 'cannot read current filesystem usage'
[[ "$disk_pct" =~ ^[0-9]+$ ]] || fail 'invalid filesystem percentage'
process="$(ps -p "$$" -o pid=,ppid=,stat=,comm=)" || fail 'cannot inspect monitor process'
init="$(ps -p 1 -o comm=)" || fail 'cannot inspect PID 1'
# No command-line arguments or environments. Consume all ps rows to avoid SIGPIPE.
top_cpu="$(ps -eo pid=,ppid=,stat=,pcpu=,pmem=,comm= --sort=-pcpu | awk -v n="$top_count" 'NR<=n')" || fail 'cannot list top CPU processes'
top_mem="$(ps -eo pid=,ppid=,stat=,pcpu=,pmem=,comm= --sort=-pmem | awk -v n="$top_count" 'NR<=n')" || fail 'cannot list top memory processes'

status() { if (( $1 >= $2 )); then printf WARN; else printf OK; fi; }
cpu_status="$(status "$cpu_pct" "$cpu_warning")"
memory_status="$(status "$memory_pct" "$memory_warning")"
disk_status="$(status "$disk_pct" "$disk_warning")"

# Bound optional status queries; systemd may not be present in containers/WSL.
system_state='unavailable (native systemd not detected or tools missing)'
service_state='not requested'
if [[ "$init" == systemd ]] && command -v systemctl >/dev/null && command -v timeout >/dev/null; then
  system_state="$(timeout 3s systemctl is-system-running 2>/dev/null)" || true
  system_state=${system_state:-unknown}
  if [[ -n "$service" ]]; then
    service_state="$(timeout 3s systemctl is-active -- "$service" 2>/dev/null)" || true
    service_state=${service_state:-unknown}
  fi
elif [[ -n "$service" ]]; then
  service_state=unavailable
fi

if [[ "$json" == true ]]; then
  # Standard JSON encoder escapes strings (even unusual process names).
  python3 - "$cores" "$cpu_pct" "$load1" "$load5" "$load15" "$uptime_seconds" "$total" "$available" "$memory_pct" "$disk_pct" "$cpu_warning" "$memory_warning" "$disk_warning" "$cpu_status" "$memory_status" "$disk_status" "$init" "$system_state" "$service" "$service_state" "$top_cpu" "$top_mem" <<'PY'
import json, sys
(cores, cpu, l1, l5, l15, uptime, total, available, mem, disk,
 cw, mw, dw, cs, ms, ds, init, system, service, state, cpus, mems) = sys.argv[1:]
def processes(rows):
    result = []
    for row in rows.splitlines():
        fields = row.split(maxsplit=5)
        if len(fields) != 6:
            raise ValueError("unexpected process row")
        pid, ppid, stat, pcpu, pmem, name = fields
        result.append(dict(pid=int(pid), ppid=int(ppid), state=stat,
                           cpu_pct=float(pcpu), memory_pct=float(pmem), name=name))
    return result
try:
    print(json.dumps({
        "cpu": {"logical": int(cores), "used_pct": int(cpu), "threshold": int(cw), "status": cs},
        "memory": {"total_kib": int(total), "available_kib": int(available), "used_pct": int(mem), "threshold": int(mw), "status": ms},
        "disk": {"used_pct": int(disk), "threshold": int(dw), "status": ds, "scope": "current filesystem"},
        "load_average": [float(l1), float(l5), float(l15)], "uptime_seconds": int(uptime),
        "init": init, "systemd_state": system, "service": {"unit": service or None, "state": state},
        "top_cpu_processes": processes(cpus), "top_memory_processes": processes(mems)
    }, allow_nan=False, indent=2))
except (ValueError, TypeError) as exc:
    print(f"ERROR: cannot encode metrics: {exc}", file=sys.stderr)
    sys.exit(1)
PY
else
  printf 'CPU_LOGICAL=%s\nCPU_USED_PCT=%s\nLOAD_AVERAGES=%s %s %s\nUPTIME_SECONDS=%s\n' "$cores" "$cpu_pct" "$load1" "$load5" "$load15" "$uptime_seconds"
  printf 'MEM_TOTAL_KIB=%s\nMEM_AVAILABLE_KIB=%s\nMEM_USED_PCT=%s\nDISK_USED_PCT=%s\n' "$total" "$available" "$memory_pct" "$disk_pct"
  printf 'MONITOR_PROCESS=%s\nPID1_COMMAND=%s\n' "$process" "$init"
  printf 'CPU_STATUS=%s (threshold=%s%%)\nMEMORY_STATUS=%s (threshold=%s%%)\nDISK_STATUS=%s (threshold=%s%%)\n' "$cpu_status" "$cpu_warning" "$memory_status" "$memory_warning" "$disk_status" "$disk_warning"
  printf 'TOP_CPU_PROCESSES (PID PPID STATE CPU%% MEM%% NAME):\n%s\nTOP_MEMORY_PROCESSES (PID PPID STATE CPU%% MEM%% NAME):\n%s\n' "$top_cpu" "$top_mem"
  printf 'SYSTEMD_STATE=%s\nSERVICE_STATE=%s\nSNAPSHOT_COMPLETE\n' "$system_state" "$service_state"
fi
