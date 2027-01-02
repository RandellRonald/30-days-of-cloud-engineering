# Day 03: Independent exercises

Run on your local Ubuntu/WSL in the repository root. Do not use sudo, change services or terminate other processes. Keep actual machine details private.

## Try first

1. Find the current shell PID and parent PID. Start a harmless background process, inspect it, and terminate only that disposable child and wait for it to end.
2. Count logical processors and read 1-, 5- and 15-minute load averages. Explain why load is not CPU utilization.
3. Inspect available RAM and disk usage. Identify which numbers you would investigate when the machine slows down.
4. Identify PID 1. If it is systemd, inspect its overall state; otherwise explain why systemctl is not required.
5. Run the resource monitor with default settings, with thresholds of 0, and as JSON. Explain which output changes and why there is no real resource stress.

## Solutions (try before opening)

<details>
<summary>Show reference commands and expected output</summary>

1.
   ```bash
   echo "$$"
   ps -p "$$" -o pid,ppid,stat,comm
   sleep 30 &
   demo_pid=$!
   ps -p "$demo_pid" -o pid,ppid,stat,comm
   kill -TERM "$demo_pid"
   wait "$demo_pid" || true
   ```
   The shell prints its PID, ps lists its PID/parent/state/name, the child is named sleep (often state S), and kill requests termination of this disposable child and wait reaps it. Values vary. `$!` is the most recent background child PID.
2.
   ```bash
   getconf _NPROCESSORS_ONLN
   uptime
   cat /proc/loadavg
   ```
   Example: 4 cores and load averages 0.12, 0.09, 0.06. The final fields in /proc/loadavg describe runnable/total tasks and the most recent PID; the first three are averages.
3.
   ```bash
   free -h
   df -h .
   ```
   `free` prints total and available memory plus swap; `df` prints filesystem capacity, used, available and Use%. Actual values differ by machine.
4.
   ```bash
   ps -p 1 -o comm=
   if [[ "$(ps -p 1 -o comm=)" == systemd ]] && command -v systemctl >/dev/null; then
     timeout 3s systemctl is-system-running || true
   else
     printf 'systemd not detected; use ps and resource metrics\n'
   fi
   ```
   Expected a manager state such as running/degraded or a clear non-systemd message. No services are changed.
5.
   ```bash
   bash labs/day-03-linux-process-monitor/resource_monitor.sh
   bash labs/day-03-linux-process-monitor/resource_monitor.sh --cpu-warning 0 --memory-warning 0 --disk-warning 0
   bash labs/day-03-linux-process-monitor/resource_monitor.sh --json --top 2 | python3 -m json.tool
   ```
   All three status lines in the second snapshot must say WARN (threshold=0%); the thresholds change the reporting classification, not the resource usage. The third command prints valid JSON with at most two rows for each top-process list.

</details>

## Independent challenge

Run a monitor snapshot and write three sentences: Which filesystem does the disk reading describe? What does available RAM mean? Would you restart a service solely because the load average is high? Explain why.

## Cleanup

The monitor is read-only. The temporary sleep process is terminated by its own parent or finishes after 30 seconds; no cleanup or cloud action is necessary.
