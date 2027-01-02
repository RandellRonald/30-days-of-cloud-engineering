# Security policy

This repository is an educational Cloud Engineering lab collection, not a production service. Its original reference material is intended to be exercised in a disposable local environment.

## Supported scope

Security reports are accepted for current repository code, scripts, configurations, CI definitions and documented lab commands. Historical commits are not maintained as separate release branches.

## Reporting a vulnerability

Please **do not publish credentials, private keys, sensitive logs, exploit details or real user information in a public issue or pull request**.

1. Use GitHub's private vulnerability reporting feature in the repository's Security tab **if it is enabled**.
2. If private reporting is unavailable, contact the maintainer using a private contact method listed on their [GitHub profile](https://github.com/RandellRonald), without exposing the details publicly.
3. Share the affected file or lab, the impact, a safe non-sensitive reproduction, and the minimum environment information needed to investigate.
4. Allow the maintainer to investigate before public disclosure. There is no guaranteed response-time or patch SLA.

Ordinary documentation bugs and non-sensitive lab defects can be reported through a public issue.

## Safe lab use

- Run code in a disposable local directory or VM with an unprivileged account.
- Use synthetic files and local network fixtures; never target an unauthorized system.
- Treat temporary credentials and configuration as sensitive even in a learning environment.
- Never commit .env files, cloud credentials, private keys, Terraform state, personal data or unsanitized logs.
- Keep CI read-only and secret-free. AWS exercises are offline by default; no real resource may be created without explicit authorization, scope, cost controls and teardown.
- If credentials are accidentally exposed, revoke or rotate them; simply deleting a file is not enough.

These guidelines reduce risk but do not make the repository or its dependencies guaranteed secure.
