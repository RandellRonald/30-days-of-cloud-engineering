# Lab environment and engineering standard

## Local prerequisites

Use Ubuntu Linux on a spare VM or WSL2 Ubuntu on Windows. Start with a normal unprivileged shell. Do not run commands on production servers. Before day 1, open the terminal and check `pwd`, `uname -s`, `bash --version`, `git --version` and `python3 --version`. Docker, Nginx, Terraform and AWS CLI are only needed in their respective modules; follow the specific module setup first. No paid AWS account or cloud credentials are required.

Create a local workspace with `mkdir -p "$HOME/cloud-learning"` and `cd "$HOME/cloud-learning"`.

```bash
git clone https://github.com/RandellRonald/30-days-of-cloud-engineering.git
cd 30-days-of-cloud-engineering
```

## Module layout

Each module uses the following progression: **Beginner** (what and why), **Practical** (run and understand a working project), **Engineering** (tradeoffs, reliability, security, troubleshooting). Each module's `labs/day-NN-topic/README.md` describes:
- Objective and real-world cloud engineering use.
- Prerequisites and commands with expected output.
- Reference solution, optional source code and explanation.
- Test commands, actual results and known limitations.
- Least privilege/security, cost and cleanup.
- Maintained Mermaid/SVG architecture or workflow diagrams when useful, annotated illustrative output clearly distinguished from actual test evidence.
- Five progressively harder exercises with separate solutions, five interview questions with answers, and a knowledge check (prefer separate exercise and interview files).
- Official documentation and real-world cloud examples.

Keep scripts/configuration and tests beside the relevant lab. Use synthetic data and localhost for network tests. Use mock AWS responses and offline Terraform validation. Never set up unattended cloud deployments or real credentials in this repository.

## Engineering verification checklist

Before publishing a new lab, run the actual entry point, automated tests, syntax/lint checks and internal link validation. Fix failures, record the date, exact commands and verified results/limitations in the lab README and PROGRESS.md. Use focused Conventional Commits and confirm published files. Prefer free local or mocked resources, never fabricated screenshots or synthetic output labelled as evidence. Every seven days audit completed labs for broken links, correctness, coverage, documentation, safety and learning gaps. Build on prior concepts rather than duplicating labs.

## Verify your own practice

Before marking a learner exercise as practised, provide sanitized command output or explain how you reproduced it. Before marking assessed, explain why the result occurred and solve a small variation. Reference code generated with AI is labelled separately. Weekly reviews focus on what can be reproduced independently.

## Safety

Use disposable directories for file changes, never operate on system files or real accounts without understanding the consequences, and use targeted cleanup. Never commit `.env`, credentials, private keys, Terraform state or sensitive logs. For any future real cloud run, confirm cost, scope, and teardown first.

## Learning references

- [GNU Bash manual](https://www.gnu.org/software/bash/manual/)
- [Ubuntu documentation](https://documentation.ubuntu.com/)
- [Docker documentation](https://docs.docker.com/)
- [AWS documentation](https://docs.aws.amazon.com/)
- [Terraform documentation](https://developer.hashicorp.com/terraform/docs)
- [GitHub Actions documentation](https://docs.github.com/actions)

## Preflight verification (2026-12-31)

The reference development Linux sandbox was checked before the course: Bash 5.2.37, Git 2.56.1 and Python 3.12.16 were available, and an isolated create/read/remove file smoke test passed. Docker, Nginx, Terraform and AWS CLI were not installed in that sandbox at the time of this check; later modules will validate their own prerequisites. This is not verification of the learner's own computer.
