# Day 03: Linux Server Health Monitor

**Status:** Expanded reference lab verified locally January 2, 2027. **Your practice:** Not yet evidenced.

## Goal

Build a read-only Linux Resource Monitor that reports sampled aggregate CPU utilization, uptime, CPU count and load, RAM, disk usage, top CPU/memory processes and optional service status. Supports human-readable text and structured JSON. Detect resource pressure with adjustable warning thresholds. Cloud engineers use these checks when a server is slow, an application fails, or a disk is nearly full.

## Prerequisites

Ubuntu or WSL2 Ubuntu, Bash, procps (`ps`, `free`, `uptime`), GNU coreutils and awk. Python 3 is needed only for JSON output and JSON tests. On Ubuntu these commands are commonly already installed; optional htop is not required. Linux exposes metrics under `/proc`. No sudo, AWS account or network connection needed. The lab is a snapshot, not a background service.

## Learn from zero

- A **program** is code stored in a file. A **process** is a running instance of it, with a unique process ID (PID) while it is alive.
- The **parent process** creates another process. Its PID is the child's PPID. PID 1 is the first visible process of the Linux environment; a container or WSL may use a different init program from a normal Ubuntu server.
- A **service** is usually a long-running background program, such as a web server. On systemd Linux, `systemctl` inspects and manages services. Services can be stopped even when the server itself is running.
- **CPU** executes instructions. Load averages report average runnable and uninterruptible tasks over 1, 5 and 15 minutes. Load 2 on a four-core server and load 2 on a one-core server have different implications; load is not CPU utilization percent.
- **RAM** holds active processes and cached data. Available memory estimates RAM that can be used without swapping; free memory alone may look small because Linux caches data. Swap is disk-backed memory, usually slower than RAM.
- **Disk space** stores files persistently. Running out can cause logs, databases and deployments to fail. Disk utilization percent is not disk I/O speed.

## Command reference

| Command | Meaning | Example / interpretation |
| --- | --- | --- |
| `ps -p $$ -o pid,ppid,stat,comm` | Inspect the current shell | PID, PPID, state, command name |
| `ps -p 1 -o comm=` | Identify the init process | `systemd` on many Ubuntu servers |
| `uptime` | Show uptime and load averages | `load average: 0.12, 0.09, 0.06` |
| `getconf _NPROCESSORS_ONLN` | Online logical processor count | `4` |
| `free -h` | Show human-readable RAM and swap | Look at available memory |
| `df -h .` | Disk usage for the current filesystem | `Use% 23%` |
| `top` | Interactive live process/resource display | Press q to exit; avoid interactive kill commands |
| `htop` | Optional interactive alternative to top | Press q or F10 to exit; may not be installed |
| `du -sh .` | Total space used by files under current directory | e.g. 12M; differs from filesystem usage |
| `pgrep -l -x sleep` | Find exact-name sleep processes | PID and process name; keep output private |
| `nice -n 10 sleep 5` | Run a disposable command at lower scheduling priority | Exits after five seconds |
| `journalctl -u nginx --no-pager -n 10` | Inspect last ten log entries for a known service | Requires systemd journal and authorized access; logs can contain secrets |
| `kill -TERM "$demo_pid"` | Request termination of your own disposable process | No output on success; never use an unrelated PID |
| `systemctl is-system-running` | Overall systemd state | `running` or `degraded`; may fail without systemd |
| `systemctl status nginx --no-pager` | Inspect a known service | Only if nginx exists and systemd is available |
| `sleep 5 &` | Start a harmless background process | Shell returns while sleep runs |
| `wait "$pid"` | Wait for your child process | Returns when it finishes |

`ps` state examples: S = sleeping, R = running or runnable, Z = zombie (exited process not yet collected by its parent). `kill -TERM PID` requests graceful termination; it is not a monitoring command. Do not signal processes you do not own or understand. Never restart a real service during this lab. Service status/log output may contain private information; keep it local.

## Visual learning: process lifecycle

```mermaid
flowchart LR
    A[Program on disk] --> B[Start process / PID assigned]
    B --> C[Runnable]
    C --> D[Running on CPU]
    D --> E[Sleeping or waiting]
    E --> C
    D --> F[Exit]
    F --> G[Parent collects exit status]
```

A process may cycle between runnable, running and waiting many times. A parent that has not reaped an exited child may leave a zombie. The lab does not change real processes.

## Mini project: Linux Server Health Monitor

```mermaid
flowchart TD
    A[Linux kernel] --> B[CPU counters / load / uptime]
    A --> C[MemTotal and MemAvailable]
    A --> D[Process table and PID 1]
    E[Current filesystem] --> F[df utilization]
    B --> G[Validate and classify]
    C --> G
    D --> G
    F --> G
    H[Optional systemctl query] --> G
    G --> I[Readable report]
    G --> J[JSON report]
```

```mermaid
flowchart LR
    A[First CPU counters] --> B[Wait one second]
    B --> C[Second CPU counters]
    C --> D[Calculate busy delta / total delta]
    D --> E[Compare configured warning threshold]
    E --> F[OK or WARN]
```

From the repository root:

```bash
bash labs/day-03-linux-process-monitor/resource_monitor.sh
bash labs/day-03-linux-process-monitor/test_resource_monitor.sh
```

Illustrative output (real values vary):

```text
CPU_LOGICAL=4
CPU_USED_PCT=12
LOAD_AVERAGES=0.12 0.09 0.06
UPTIME_SECONDS=3600
MEM_TOTAL_KIB=8000000
MEM_AVAILABLE_KIB=6000000
MEM_USED_PCT=25
DISK_USED_PCT=23
MONITOR_PROCESS= 123 100 S bash
PID1_COMMAND=systemd
CPU_STATUS=OK (threshold=85%)
MEMORY_STATUS=OK (threshold=85%)
DISK_STATUS=OK (threshold=80%)
TOP_CPU_PROCESSES (PID PPID STATE CPU% MEM% NAME):
  123 100 S 1.2 0.5 bash
TOP_MEMORY_PROCESSES (PID PPID STATE CPU% MEM% NAME):
  123 100 S 1.2 0.5 bash
SYSTEMD_STATE=running
SERVICE_STATE=not requested
SNAPSHOT_COMPLETE
```

The example is illustrative, not a screenshot of an actual server. CPU_USED_PCT is the one-second aggregate utilization (not the load average); UPTIME_SECONDS is time since boot. Top lists contain PID, parent PID, state, lifetime-average CPU percentage from ps, memory percentage and command name. They intentionally omit full command-line arguments and environment variables. A process can exit between snapshots. Container metrics may describe the host view.

Use JSON for automation and inspect a known service when supported:

```bash
bash labs/day-03-linux-process-monitor/resource_monitor.sh --json --top 3 | python3 -m json.tool
bash labs/day-03-linux-process-monitor/resource_monitor.sh --service nginx.service
```

The JSON object contains cpu, memory, disk, load_average, uptime_seconds, systemd_state, service, and the two bounded top-process lists. The native service state may be inactive, unknown or unavailable; no services are changed. Treat report names and machine metrics as private.

Force the warning path without stressing the machine:

```bash
bash labs/day-03-linux-process-monitor/resource_monitor.sh --cpu-warning 0 --memory-warning 0 --disk-warning 0
```

Expected all three status lines show WARN (threshold=0%). Warnings are informational, not failures; no processes are stopped. Invalid threshold or extra arguments exit with code 2. The script reads memory usage as floor(100 × (total − available) / total). Disk percent comes from GNU df. CPU count and memory/load may reflect host rather than container cgroup limits; this is a local educational snapshot, not production-grade container monitoring.

### How the Bash script works

1. `set -euo pipefail` helps catch unexpected errors. Setting LC_ALL=C gives predictable numeric output.
2. The argument loop validates integer thresholds from 0 to 100, with default CPU and memory 85 and disk 80; top defaults to five rows and is limited to 20.
3. Two /proc/stat samples one second apart measure CPU busy counter change divided by total counter change; idle and I/O wait are treated as idle. Guest counters are not double-counted. `read` extracts the three load averages from `/proc/loadavg`; `getconf` reports online logical cores.
4. `awk` finds MemTotal and MemAvailable in `/proc/meminfo`, validates them and calculates a percentage. These are kernel metrics, not fabricated values.
5. `df --output=pcent -- .` measures the filesystem containing the current working directory; `ps` reports the script's own PID, parent, state and command name without exposing command-line arguments.
6. The status function compares CPU/memory/disk usage to warning thresholds.
7. If PID 1 is systemd and the necessary commands are present, a three-second bounded read-only status check runs. Otherwise the script clearly reports unavailable. No service is started or stopped. Python uses a standard JSON encoder for valid escaping.

## Real-world Linux server and AWS EC2 examples

| Symptom | First read-only check | Next reasoning |
| --- | --- | --- |
| Slow API response | `uptime`, `top` | Is load high relative to CPU count? Is a process busy or waiting on I/O? |
| App unexpectedly killed | `free -h` and approved system logs | Could memory pressure be involved? Do not assume the cause from one snapshot |
| Cannot write logs | `df -h .` (from the intended log filesystem) | Is the filesystem full? Check safely before deleting any files |
| Web service unavailable | `systemctl status nginx --no-pager` on a server that actually has nginx | Check health and logs under authorized access; do not blindly restart |

EC2 sends basic instance metrics such as CPU utilization to CloudWatch. Guest OS RAM usage and filesystem usage are different from default instance metrics; they can be collected through the CloudWatch agent. For Docker, use container-aware tools such as docker stats on an authorized local container; host /proc values and container PID namespaces differ from cgroup-enforced resource limits. This lab exercises the local diagnostic concepts without installing agents, accessing AWS, or provisioning resources.

## Common command mistakes

- `ps`: the displayed CPU percent is a process lifetime average, not the same measurement as the one-second aggregate sample.
- `top` / `htop`: inspect and quit; never select a kill action merely because a process has high usage.
- `free -h`: use available memory, not just free; cache is often reclaimable.
- `df -h .` versus `du -sh .`: filesystem capacity versus files beneath a directory; deleted-but-open files and permissions can complicate comparison.
- `pgrep`: use exact-name matching to avoid selecting an unintended process. Do not use its output as a kill list.
- `nice`: positive values lower scheduling priority; a normal user cannot generally raise priority beyond permissions.
- `systemctl` / `journalctl`: availability and access differ by distribution, container and WSL setup. Avoid restarting services and sharing private logs.
- `uptime`: load average is not CPU percent.
- `kill`: practice only with the specific child PID you just created, as shown below.

```bash
# A disposable child only; no existing system process is targeted.
sleep 30 &
demo_pid=$!
ps -p "$demo_pid" -o pid,ppid,stat,comm
kill -TERM "$demo_pid"
wait "$demo_pid" || true
```

Expected: the process is initially listed as sleep; wait may report termination. It is then reaped by the shell. Never substitute another PID or use killall.

## Practice and interview preparation

- [Five independent exercises and solutions](exercises.md)
- [Five interview questions with answers and a short assessment](interview-questions.md)

## Verification

Locally verified January 2, 2027 using a non-root Linux sandbox:

```bash
bash -n labs/day-03-linux-process-monitor/resource_monitor.sh
bash -n labs/day-03-linux-process-monitor/test_resource_monitor.sh
bash labs/day-03-linux-process-monitor/resource_monitor.sh
bash labs/day-03-linux-process-monitor/test_resource_monitor.sh
```

All five documented exercise solutions also ran successfully in the sandbox. Nine test groups passed: CPU utilization/count/uptime/load; real memory arithmetic and disk; process/manager detection; boundary threshold logic; invalid input/help; read-only behavior; JSON validity and process lists; unsupported OS and mocked systemd status; new option validation. The sandbox did not run systemd as PID 1, so the unavailable branch is live-verified; native systemd on a real server remains unverified; mocked degraded/inactive query handling is exercised. No service was modified or cloud resources created.

## Troubleshooting and cleanup

- If `systemctl` reports that the system was not booted with systemd, use the read-only process/metrics tools instead. The lab does not require changing your WSL settings.
- If a command is missing, use the intended Ubuntu/WSL distribution. Do not install packages on a production system without approval.
- If a snapshot shows WARN, compare another reading and investigate the workload or filesystem; do not kill tasks or delete files to force a green result.
- The monitor writes no files and starts no persistent processes. The exercises terminate and reap only their own disposable sleep child, which otherwise ends by itself. The automated tests clean their private scratch directory.

## Learning resources

- [AWS EC2 default CloudWatch metrics](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/viewing_metrics_with_cloudwatch.html)
- [AWS CloudWatch host metrics](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Agent-OpenTelemetry-config-collect-host-metrics.html)
- [Day 02 permissions](../day-02-linux-permissions/README.md)
- [Daily progress tracker](../../PROGRESS.md)
