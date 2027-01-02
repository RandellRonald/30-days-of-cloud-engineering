# Contributing

Thank you for improving the 30 Days of Cloud Engineering learning repository. The aim is to make each lab safe, clear, reproducible and useful for learners.

## What makes a good contribution?

- Fix a reproducible defect, outdated technical claim, broken local link or misleading instruction.
- Improve a test, a troubleshooting note, an architecture diagram or a realistic exercise.
- Explain the cloud-engineering context without making claims about personal mastery, certification, verified deployments or cost unless evidence actually supports them.
- Prefer a small focused change over unrelated formatting or dependency upgrades.

For a substantial new lab or architecture change, open a lab suggestion first so that the learning sequence and safety constraints remain coherent.

## Local development

1. Fork or clone the repository, then create a short descriptive branch.
2. Read the [lab standard](docs/lab-guide.md) and [safety policy](SECURITY.md).
3. Keep lab code, documentation and offline tests together under its `labs/day-NN-topic/` directory.
4. Start with a normal unprivileged Linux shell. Use isolated temporary directories, synthetic data, and loopback-only network fixtures.
5. Install Bash, Python 3, Git and ShellCheck using a trusted distribution or the [official ShellCheck release](https://github.com/koalaman/shellcheck/releases). On Ubuntu, ShellCheck is available through the package manager.

Run the complete local quality check:

```bash
bash scripts/check_all.sh
```

Each `test_*.sh` script should be non-interactive, exit nonzero on failure, clean up its own test fixtures, and run offline without real cloud credentials or resources. Future labs requiring additional tooling must document and explicitly integrate their prerequisites rather than hiding a skipped check.

## Documentation and evidence

- Document exact commands and explain the expected result. Label example output as illustrative unless it was actually observed.
- Include setup, cleanup, known limitations, security assumptions and useful official technical references.
- Never mark an exercise as personally practised or assessed without the learner's own sanitized output or demonstrated understanding.
- Do not confuse reference verification, automated test success, personal practice or live deployment.
- Use relative links to repository files and include a meaningful description of what a diagram or screenshot demonstrates.
- Never add secrets, private identifiers, real customer data, Terraform state or deployment credentials to files, logs, issue descriptions or screenshots.

## Pull request checklist

- Describe why the change is useful and keep the diff focused.
- Confirm Bash syntax, ShellCheck, local lab regression tests and Markdown checks pass.
- State the exact tests actually run and any remaining limitations.
- Do not claim a production deployment unless it was explicitly approved and separately verified.
- Review the [code of conduct](CODE_OF_CONDUCT.md) and [MIT license](LICENSE).

Use meaningful commit messages such as `fix(linux): handle invalid threshold input` or `docs(networking): explain CIDR examples`. By submitting a contribution, you agree that your original contribution can be distributed under the repository's MIT license. If material came from another project, disclose its source and licensing before including it.
