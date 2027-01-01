# Day 03: Linux processes, services and resource monitoring

**Status:** Reference lab verified locally January 1, 2027, prepared ahead of the scheduled Day 03 lesson. **Your practice:** Not yet evidenced.

## Goal

Build a read-only Linux Resource Monitor that reports CPU count and load, memory, disk usage, a running process and service-manager availability. Detect resource pressure with adjustable warning thresholds. Cloud engineers use these checks when a server is slow, an application fails, or a disk is nearly full.

## Prerequisites

Ubuntu or WSL2 Ubuntu, Bash, procps (`ps`, `free`, `uptime`), GNU coreutils and awk. Linux exposes metrics under `/proc`. No sudo, AWS account or network connection needed. The lab is a snapshot, not a background service.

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
| `systemctl is-system-running` | Overall systemd state | `running` or `degraded`; may fail without systemd |
| `systemctl status nginx --no-pager` | Inspect a known service | Only if nginx exists and systemd is available |
| `sleep 5 &` | Start a harmless background process | Shell returns while sleep runs |
| `wait "$pid"` | Wait for your child process | Returns when it finishes |

`ps` state examples: S = sleeping, R = running or runnable, Z = zombie (exited process not yet collected by its parent). `kill -TERM PID` requests graceful termination; it is not a monitoring command. Do not signal processes you do not own or understand. Never restart a real service during this lab. Service status/log output may contain private information; keep it local.

## Mini project: Linux Resource Monitor

```text
Linux kernel /proc, ps, df, getconf
          |
          v
  Parse and validate real metrics
          |
          v
 Compare measured RAM/disk to thresholds
          |
          v
 Read-only systemd availability check
          |
          v
 Print snapshot + informational WARN or OK
```

From the repository root:

```bash
bash labs/day-03-linux-process-monitor/resource_monitor.sh
bash labs/day-03-linux-process-monitor/test_resource_monitor.sh
```

Illustrative output (real values vary):

```text
CPU_LOGICAL=4
LOAD_AVERAGES=0.12 0.09 0.06
MEM_TOTAL_KIB=8000000
MEM_AVAILABLE_KIB=6000000
MEM_USED_PCT=25
DISK_USED_PCT=23
MONITOR_PROCESS= 123 100 S bash
PID1_COMMAND=systemd
MEMORY_STATUS=OK (threshold=85%)
DISK_STATUS=OK (threshold=80%)
SYSTEMD_STATE=running
SNAPSHOT_COMPLETE
```

Force the warning path without stressing the machine:

```bash
bash labs/day-03-linux-process-monitor/resource_monitor.sh --memory-warning 0 --disk-warning 0
```

Expected both status lines show WARN (threshold=0%). Warnings are informational, not failures; no processes are stopped. Invalid threshold or extra arguments exit with code 2. The script reads memory usage as floor(100 × (total − available) / total). Disk percent comes from GNU df. CPU count and memory/load may reflect host rather than container cgroup limits; this is a local educational snapshot, not production-grade container monitoring.

### How the Bash script works

1. `set -euo pipefail` helps catch unexpected errors. Setting LC_ALL=C gives predictable numeric output.
2. The argument loop validates integer thresholds from 0 to 100, with default memory 85 and disk 80.
3. `read` extracts the three load averages from `/proc/loadavg`; `getconf` reports online logical cores.
4. `awk` finds MemTotal and MemAvailable in `/proc/meminfo`, validates them and calculates a percentage. These are kernel metrics, not fabricated values.
5. `df --output=pcent -- .` measures the filesystem containing the current working directory; `ps` reports the script's own PID, parent, state and command name without exposing command-line arguments.
6. The status function compares memory/disk usage to warning thresholds.
7. If PID 1 is systemd and the necessary commands are present, a three-second bounded read-only status check runs. Otherwise the script clearly reports unavailable. No service is started or stopped.

## Real-world Linux server and AWS EC2 examples

| Symptom | First read-only check | Next reasoning |
| --- | --- | --- |
| Slow API response | `uptime`, `top` | Is load high relative to CPU count? Is a process busy or waiting on I/O? |
| App unexpectedly killed | `free -h` and approved system logs | Could memory pressure be involved? Do not assume the cause from one snapshot |
| Cannot write logs | `df -h .` (from the intended log filesystem) | Is the filesystem full? Check safely before deleting any files |
| Web service unavailable | `systemctl status nginx --no-pager` on a server that actually has nginx | Check health and logs under authorized access; do not blindly restart |

EC2 sends basic instance metrics such as CPU utilization to CloudWatch. Guest OS RAM usage and filesystem usage are different from default instance metrics; they can be collected through the CloudWatch agent. This lab exercises the local diagnostic concepts without installing agents, accessing AWS, or provisioning resources.

## Practice and interview preparation

- [Five independent exercises and solutions](exercises.md)
- [Five interview questions with answers and a short assessment](interview-questions.md)

## Verification

Locally verified January 1, 2027 using a non-root Linux sandbox:

```bash
bash -n labs/day-03-linux-process-monitor/resource_monitor.sh
bash -n labs/day-03-linux-process-monitor/test_resource_monitor.sh
bash labs/day-03-linux-process-monitor/resource_monitor.sh
bash labs/day-03-linux-process-monitor/test_resource_monitor.sh
```

All five documented exercise solutions also ran successfully in the sandbox. Six test groups passed: CPU/load snapshot, real memory arithmetic and disk, process/manager detection, boundary threshold logic, invalid arguments/help, and read-only behavior. The sandbox did not run systemd as PID 1, so the unavailable branch is live-verified; a native systemd service-manager check remains unverified. No service was modified or cloud resources created.

## Troubleshooting and cleanup

- If `systemctl` reports that the system was not booted with systemd, use the read-only process/metrics tools instead. The lab does not require changing your WSL settings.
- If a command is missing, use the intended Ubuntu/WSL distribution. Do not install packages on a production system without approval.
- If a snapshot shows WARN, compare another reading and investigate the workload or filesystem; do not kill tasks or delete files to force a green result.
- The monitor writes no files and starts no persistent processes. The exercises use a short-lived sleep that ends by itself. The automated tests clean their private scratch directory.

## Learning resources

- [AWS EC2 default CloudWatch metrics](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/viewing_metrics_with_cloudwatch.html)
- [AWS CloudWatch host metrics](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/CloudWatch-Agent-OpenTelemetry-config-collect-host-metrics.html)
- [Day 02 permissions](../day-02-linux-permissions/README.md)
- [Daily progress tracker](../../PROGRESS.md)
