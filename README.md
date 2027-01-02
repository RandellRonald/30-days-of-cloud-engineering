# 30 Days of Cloud Engineering

[![Repository quality checks](https://github.com/RandellRonald/30-days-of-cloud-engineering/actions/workflows/quality.yml/badge.svg)](https://github.com/RandellRonald/30-days-of-cloud-engineering/actions/workflows/quality.yml)

**Randell Ronald · January 1–30, 2027 · Beginner to entry-level Cloud Engineering**

A practical, open learning portfolio covering **Linux administration, computer networking, Docker, AWS, Terraform, CI/CD and DevOps**. Start with an ordinary Linux terminal, then build increasingly realistic cloud-infrastructure exercises with reproducible commands, verified reference implementations, tests, troubleshooting guidance and cleanup instructions.

The repository is designed for students, entry-level cloud engineers and anyone who wants to understand how infrastructure works rather than only memorize service names.

> **Evidence policy:** AI-assisted reference labs and independently completed learner practice are recorded separately. Publishing a lab or passing its automated tests is not evidence of personal mastery. AWS work is local/offline unless a real deployment is separately approved and verified. No live cloud deployment or cloud spend is claimed.

## Start here

1. Read the [lab environment and safety guide](docs/lab-guide.md).
2. Follow the daily roadmap below or browse the [lab directory](labs/README.md).
3. Check the [progress and evidence tracker](PROGRESS.md) for verified reference status, known limitations and personal practice status.

### First terminal lab

Use disposable local Ubuntu Linux or WSL2 rather than a production server. Start with a normal unprivileged terminal, Bash, Git and Python 3.

```bash
git clone https://github.com/RandellRonald/30-days-of-cloud-engineering.git
cd 30-days-of-cloud-engineering
bash labs/day-01-linux-filesystem/filesystem_lab.sh
bash labs/day-01-linux-filesystem/test_filesystem_lab.sh
```

The first lab creates a temporary workspace, demonstrates filesystem operations and cleans up its own files. Read the linked lab before running additional commands.

## Learning architecture

```mermaid
flowchart LR
    A["Linux & automation<br/>Days 01–07"] --> B["Networking & web<br/>Days 08–14"]
    B --> C["Docker & containers<br/>Days 15–21"]
    C --> D["AWS, IaC & CI/CD<br/>Days 22–28"]
    D --> E["Integrated capstone<br/>Days 29–30"]
```

| Phase | Practical milestone (planned) |
| --- | --- |
| Linux & automation | System monitoring, safe automation and backup/restore checks |
| Networking & web | Network diagnostics, local TLS and reverse proxy |
| Docker & containers | Multi-service application with networking, storage and health checks |
| AWS & DevOps | Offline IAM, EC2, VPC and S3 models; Terraform validation and CI/CD |
| Capstone | Validated infrastructure design, application runbook, rollback and teardown |

## 30-day roadmap

Only existing references are linked. Planned labs are not represented as completed work; [PROGRESS.md](PROGRESS.md) is the authoritative evidence tracker.

| Day | Topic | Practical outcome | Lab |
| --- | --- | --- | --- |
| 01 | Linux filesystem navigation | Create and inspect files safely; practise paths, permissions context and cleanup. | [Open lab](labs/day-01-linux-filesystem/README.md) |
| 02 | File permissions, users and groups | Test ownership, executable bits, modes and least-privilege permissions. | [Open lab](labs/day-02-linux-permissions/README.md) |
| 03 | Processes, services and resource monitoring | Build and validate a local CPU, memory, disk and process monitor. | [Open lab](labs/day-03-linux-process-monitor/README.md) |
| 04 | Bash scripting and automation | Write parameterized scripts with validation, exit codes and safe error handling. | Planned |
| 05 | Packages and environment variables | Inspect package metadata, installation workflows and environment configuration. | Planned |
| 06 | SSH, SCP and remote access | Practise secure authentication and file transfer in an isolated local environment. | Planned |
| 07 | Linux monitoring and backup project | Combine health monitoring, backup, restore checks and a runbook. | Planned |
| 08 | IP addresses, subnets and CIDR | Calculate address ranges and inspect network configuration. | Planned |
| 09 | TCP, UDP, ports and sockets | Investigate listeners, connections and connectivity failures. | Planned |
| 10 | DNS resolution and diagnostics | Trace DNS lookup behaviour and diagnose resolution problems. | Planned |
| 11 | HTTP methods, headers and status codes | Inspect local HTTP requests, responses and error cases. | Planned |
| 12 | HTTPS, TLS and certificates | Create an isolated certificate lab and understand TLS validation. | Planned |
| 13 | Nginx and reverse proxy | Configure and test an HTTP reverse proxy with safe local binding. | Planned |
| 14 | Secure web infrastructure project | Combine HTTP, HTTPS, proxying and troubleshooting documentation. | Planned |
| 15 | Docker fundamentals | Run, inspect and stop an isolated container; understand lifecycle and images. | Planned |
| 16 | Docker images and Dockerfiles | Build a small reproducible image with a focused Dockerfile. | Planned |
| 17 | Docker volumes and persistence | Test data persistence and backup/restore without touching real data. | Planned |
| 18 | Docker networking | Connect services using a local container network. | Planned |
| 19 | Docker Compose | Describe and start a small multi-service local application. | Planned |
| 20 | Container security and optimization | Test non-root execution, image hygiene and constrained runtime. | Planned |
| 21 | Multi-container application project | Combine application, database, reverse proxy and health checks. | Planned |
| 22 | Cloud fundamentals and AWS architecture | Model a cloud architecture and service responsibility boundaries locally. | Planned |
| 23 | AWS IAM | Analyse least-privilege policy examples offline; no credentials required. | Planned |
| 24 | AWS EC2 | Model compute provisioning, bootstrap and instance access offline. | Planned |
| 25 | AWS VPC and networking | Model subnets, routing and security groups with diagrams and validation. | Planned |
| 26 | AWS S3 | Model buckets, object lifecycle and access-control requirements offline. | Planned |
| 27 | Terraform | Write and validate declarative infrastructure without applying it. | Planned |
| 28 | GitHub Actions and CloudWatch | Build a local/CI validation pipeline and monitoring design. | Planned |
| 29 | Integrated AWS application lab | Combine validated offline infrastructure and an application deployment design. | Planned |
| 30 | Capstone and operational runbooks | Assemble evidence, architecture, validation, rollback and teardown guidance. | Planned |

## How each lab works

Every published lab should include:

- **Learning objective and architecture:** what the technology solves in cloud operations.
- **Practical commands:** prerequisites, reproducible setup, useful output, troubleshooting and real examples.
- **Reference implementation and verification:** source or configuration where appropriate, test commands, observed results and limitations.
- **Security and cleanup:** least privilege, isolated fixtures, no committed credentials, clear cost boundaries and targeted teardown.
- **Independent practice:** exercises, interview questions and a short knowledge check.

Review completed work every seven days. Keep sanitized personal evidence separate from the reference solution and be ready to explain why commands behave as they do.

## Repository quality checks

The [quality workflow](.github/workflows/quality.yml) runs on pull requests and pushes to `main`. It checks Bash syntax, ShellCheck diagnostics, offline lab regression tests, Markdown links/fences and the checker’s own unit tests. These are automated reference checks, not personal exercise scores or production certifications.

To reproduce the checks on Linux with Bash, Python 3, Git and [ShellCheck](https://www.shellcheck.net/) installed:

```bash
bash scripts/check_all.sh
```

The Markdown checker validates local repository paths and anchors without network requests. External documentation links are not fetched by CI, so a temporary third-party outage does not fail the labs. Report outdated external references through an issue.

## Safety and cloud costs

- Run labs locally with synthetic data and localhost networking first.
- Never commit AWS credentials, API tokens, SSH private keys, Terraform state, real identifiers or sensitive logs.
- Do not use production systems, public ingress or automated provisioning as a shortcut.
- Cloud exercises use offline validation by default; a real deployment must have explicit scope, cost limits and verified teardown.

## Project navigation

- [Progress and independent practice evidence](PROGRESS.md)
- [Lab environment and engineering standard](docs/lab-guide.md)
- [Contributing and local quality checks](CONTRIBUTING.md)
- [Security reporting](SECURITY.md)
- [Code of conduct](CODE_OF_CONDUCT.md)
- [MIT license](LICENSE)

This is a learning portfolio in progress. Focused corrections, test improvements and helpful beginner-friendly explanations are welcome.

[GitHub profile · Randell Ronald](https://github.com/RandellRonald)
