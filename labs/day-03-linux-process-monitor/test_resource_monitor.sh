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
cpu="$(field CPU_USED_PCT)"
if [[ ! "$cpu" =~ ^[0-9]+$ ]] || (( cpu > 100 )); then fail CPU_usage; fi
[[ "$(field UPTIME_SECONDS)" =~ ^[0-9]+$ ]] || fail uptime
printf 'PASS: actual CPU utilization, CPU count, uptime and load snapshot\n'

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
output="$(bash "$lab" --cpu-warning 0 --memory-warning 0 --disk-warning 0)"
[[ "$(field CPU_STATUS)" == 'WARN (threshold=0%)' && "$(field MEMORY_STATUS)" == 'WARN (threshold=0%)' && "$(field DISK_STATUS)" == 'WARN (threshold=0%)' ]] || fail warning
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

# JSON is decoded independently; compare internal arithmetic and bounded lists.
bash "$lab" --json --top 2 --cpu-warning 0 --memory-warning 0 --disk-warning 0 | python3 -c '
import json, sys
r=json.load(sys.stdin)
assert all(r[k]["status"] == "WARN" for k in ("cpu","memory","disk"))
assert 0 <= r["cpu"]["used_pct"] <= 100
assert r["memory"]["used_pct"] == 100*(r["memory"]["total_kib"]-r["memory"]["available_kib"])//r["memory"]["total_kib"]
assert len(r["load_average"]) == 3 and r["uptime_seconds"] >= 0
for key in ("top_cpu_processes","top_memory_processes"):
    rows=r[key]
    assert 1 <= len(rows) <= 2
    assert all(isinstance(x["pid"],int) and x["pid"]>0 and x["ppid"]>=0 and x["state"] and x["name"] for x in rows)
metric_pairs=(("top_cpu_processes","cpu_pct"),("top_memory_processes","memory_pct"))
for key, metric in metric_pairs:
    values=[x[metric] for x in r[key]]
    assert values == sorted(values, reverse=True)
'
printf 'PASS: JSON schema, arithmetic, bounded sorted process lists\n'

# Stub only commands selected from PATH in a private fixture. No real service changes.
mkdir mock
real_ps="$(command -v ps)"
export REAL_PS="$real_ps"
cat > mock/uname <<'MOCK'
#!/usr/bin/env bash
printf 'Darwin\n'
MOCK
cat > mock/ps <<'MOCK'
#!/usr/bin/env bash
if [[ "$*" == '-p 1 -o comm=' ]]; then
  printf 'systemd\n'
else
  exec "$REAL_PS" "$@"
fi
MOCK
cat > mock/systemctl <<'MOCK'
#!/usr/bin/env bash
case "$*" in
  is-system-running) printf 'degraded\n'; exit 1 ;;
  'is-active -- example.service') printf 'inactive\n'; exit 3 ;;
  *) exit 90 ;;
esac
MOCK
chmod 700 mock/*
if output="$(PATH="$PWD/mock:$PATH" bash "$lab" 2>&1)"; then fail unsupported; fi
[[ "$output" == *'ERROR: Linux is required'* ]] || fail unsupported_error
rm -- mock/uname
output="$(PATH="$PWD/mock:$PATH" bash "$lab" --service example.service)"
[[ "$(field SYSTEMD_STATE)" == degraded && "$(field SERVICE_STATE)" == inactive ]] || fail service_mock
rm -- mock/ps mock/systemctl
rmdir mock
printf 'PASS: unsupported OS and mocked read-only systemd query paths\n'

for args in '--top 0' '--top 21' '--cpu-warning 101' '--service -x'; do
  read -r flag value <<< "$args"
  if output="$(bash "$lab" "$flag" "$value" 2>&1)"; then fail invalid_extra; fi
  [[ "$output" == *'ERROR: invalid argument'* ]] || fail invalid_message
done
printf 'PASS: new command options reject unsafe/invalid input\n'
