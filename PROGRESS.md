# Daily progress and evidence tracker

Reference lab: **Planned** → **Published** → **Verified** (only after actual test execution). Personal practice: **Not yet evidenced** → **Practised** → **Assessed** (only with learner output or demonstrated understanding).

No practical work is marked complete in advance. Record a test command and result in each lab. Personal exercise results may be summarized here after review without publishing private data.

| Day | Topic | Reference lab | Personal practice |
| --- | --- | --- | --- |
| 01 | Linux fundamentals and filesystem navigation | [Verified reference lab](labs/day-01-linux-filesystem/README.md) | Not yet evidenced |
| 02 | File permissions, users, groups and ownership | [Verified reference lab](labs/day-02-linux-permissions/README.md) | Not yet evidenced |
| 03 | Processes, services and system resource monitoring | [Verified reference lab](labs/day-03-linux-process-monitor/README.md) | Not yet evidenced |
| 04 | Bash scripting and task automation | Planned | Not yet evidenced |
| 05 | Package management and environment variables | Planned | Not yet evidenced |
| 06 | SSH, SCP and secure remote access | Planned | Not yet evidenced |
| 07 | Linux system health monitoring and backup project | Planned | Not yet evidenced |
| 08 | IP addresses, subnets and CIDR | Planned | Not yet evidenced |
| 09 | TCP, UDP, ports and sockets | Planned | Not yet evidenced |
| 10 | DNS resolution and diagnostics | Planned | Not yet evidenced |
| 11 | HTTP methods, headers and status codes | Planned | Not yet evidenced |
| 12 | HTTPS, TLS certificates and encryption | Planned | Not yet evidenced |
| 13 | Nginx and reverse proxy | Planned | Not yet evidenced |
| 14 | Secure web infrastructure lab | Planned | Not yet evidenced |
| 15 | Docker fundamentals and container lifecycle | Planned | Not yet evidenced |
| 16 | Docker images and Dockerfiles | Planned | Not yet evidenced |
| 17 | Docker volumes and persistent storage | Planned | Not yet evidenced |
| 18 | Docker networking and container communication | Planned | Not yet evidenced |
| 19 | Docker Compose and multi-container applications | Planned | Not yet evidenced |
| 20 | Container security and image optimization | Planned | Not yet evidenced |
| 21 | Containerized application with reverse proxy, database and health checks | Planned | Not yet evidenced |
| 22 | Cloud fundamentals and AWS architecture | Planned | Not yet evidenced |
| 23 | AWS IAM and access management | Planned | Not yet evidenced |
| 24 | AWS EC2 and compute infrastructure | Planned | Not yet evidenced |
| 25 | AWS VPC, subnets, routing and security groups | Planned | Not yet evidenced |
| 26 | AWS S3 and object storage | Planned | Not yet evidenced |
| 27 | Terraform and infrastructure as code | Planned | Not yet evidenced |
| 28 | GitHub Actions, CI/CD and CloudWatch monitoring | Planned | Not yet evidenced |
| 29 | Integrated AWS infrastructure and application lab (offline) | Planned | Not yet evidenced |
| 30 | Validation, architecture, deployment, rollback and teardown runbooks | Planned | Not yet evidenced |

## Weekly reviews

- Day 7: Linux & automation
- Day 14: Networking & web infrastructure
- Day 21: Docker & containers
- Day 28: AWS & DevOps
- Day 30: Capstone and evidence-based skills summary

## Evidence notes

Day 01 reference lab: locally verified December 31, 2026 with Bash syntax check, smoke test, cleanup check, help and invalid-argument test. Personal practice remains unverified. No cloud deployments have been verified yet.

Day 02 reference lab: locally verified January 1, 2027 as a non-root Linux user; both Bash syntax checks, six test groups, and Day 01 regression passed. Personal practice remains not yet evidenced.

Day 02 follow-up review January 1, 2027: found and fixed a test-harness failure under caller umask 0777; all six test groups now pass with normal and restrictive caller masks. Independently executed all five documented exercise solutions, including real mode changes, direct execution denial and insecure-file detection; Day 01 regression passed. Added server/EC2 examples and safe exercise setup and cleanup. Reference complete; personal practice remains not yet evidenced.

Day 03 reference lab: prepared early January 1, 2027. Both Bash syntax checks, six actual local test groups, five exercise solutions, and Day 01–02 regression tests passed; non-systemd fallback verified, native systemd branch not live-tested. No deployment, cloud spend or personal practice claimed.

Day 03 expanded reference January 2: one-second aggregate CPU sample, uptime, top CPU/RAM processes, optional service query, JSON, nine test groups including mocked service/unsupported OS and invalid arguments; Day 01–02 regression passed. Native systemd live check not verified. Personal practice remains not yet evidenced.
