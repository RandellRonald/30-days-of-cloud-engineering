# Day 03: Interview preparation

1. What is the difference between a program, process and service?
2. What are PID and PPID?
3. How is Linux load average different from CPU utilization?
4. Why is available memory usually more useful than free memory alone?
5. An EC2 application is slow and disk usage is 95%. What read-only checks would you perform first, and what should you avoid doing immediately?

<details>
<summary>Check your answers</summary>

1. A program is code, a process is a running instance, and a service is usually a long-running managed background program.
2. PID identifies a process while it runs, PPID identifies its parent.
3. Load is the average number of runnable and uninterruptible tasks across time windows; CPU utilization measures how much processor time is busy.
4. Linux uses RAM for caches that may be reclaimable. Available memory estimates RAM usable without swapping, while free means currently unused.
5. Check uptime/load, available memory, filesystem usage and the known service's status under authorized access. Determine why space is low before deleting logs or restarting services. CloudWatch can help compare trends, but guest filesystem usage needs suitable collection.

</details>

## Short assessment

If a machine with four logical CPUs reports 1-minute load 8.0 and 15-minute load 0.5, is its recent workload likely higher than usual? Explain what else you would check before concluding the CPU is the bottleneck.
