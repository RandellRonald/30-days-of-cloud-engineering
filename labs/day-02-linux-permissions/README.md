# Day 02: Linux file permissions, users, groups and ownership

**Status:** Reference lab verified locally on January 1, 2027. **Your practice:** Not yet evidenced.

## Goal

Learn who can read, change and execute a Linux file. Build a Linux File Permission Manager that creates disposable sample files, inspects their actual permissions, reports insecure settings and cleans up automatically.

Cloud engineers secure SSH private keys, application configuration, deployment scripts and mounted container files using these skills. An EC2 Linux instance uses the same permission model. IAM controls access to AWS APIs; Linux permissions control access inside its operating system.

## Prerequisites

Ubuntu Linux or WSL2 Ubuntu, Bash and GNU coreutils. Use a normal user, not sudo. Store the lab in your Linux filesystem, not beneath a Windows-mounted drive such as `/mnt/c`, where permission behavior may differ. No cloud account or paid services are needed.

## Learn from zero

Every file has an **owner** (one user) and an assigned **group**. A user is an account; a group is a collection of accounts. Linux checks the applicable permission class: owner, group or others.

Example:

```text
-rwxr-xr-x
| |  |  |
| |  |  +-- others: read and execute
| |  +----- group: read and execute
| +-------- owner: read, write and execute
+---------- file type (- regular file, d directory)
```

| Letter | Value | On a file | On a directory |
| --- | --- | --- | --- |
| r | 4 | Read contents | List names |
| w | 2 | Change contents | Create, remove or rename entries (also needs x) |
| x | 1 | Execute directly | Traverse/access entries |
| - | 0 | Permission absent | Permission absent |

Add the values independently for each class. `7 = 4+2+1`, `6 = 4+2`, `5 = 4+1`, `4 = 4`, `0 = none`.

| Mode | Symbolic permissions | Typical use |
| --- | --- | --- |
| 755 | rwxr-xr-x | Public executable, owner can edit |
| 644 | rw-r--r-- | Non-secret documentation |
| 600 | rw------- | Private configuration or private key |
| 700 | rwx------ | Private directory or personal script |

These are typical policies, not universal guarantees. The file owner, parent directories, ACLs, mounts and privileged accounts also matter. A permission mode is not encryption.

## Command reference

Examples use files you created inside a disposable directory.

| Command | Meaning | Example result |
| --- | --- | --- |
| `whoami` | Current username | `learner` |
| `id` | User/group IDs and memberships | `uid=1000(learner) ...` |
| `groups` | Current group memberships | `learner` |
| `ls -l notes.txt` | Show file permissions, owner and group | `-rw-r--r-- ...` |
| `stat -c '%a %A %U %G' notes.txt` | Numeric/symbolic mode and owner/group | `644 -rw-r--r-- learner learner` |
| `chmod 600 private.conf` | Set owner read/write only | Usually silent on success |
| `chmod u+x run.sh` | Add execute permission for owner | Usually silent |
| `chown learner notes.txt` | Change owner (if allowed) | No output on success; often requires privilege |
| `chgrp learner notes.txt` | Change assigned group | Allowed for an owner to a group they belong to |
| `umask` | Show permissions removed from new files/directories | `0022` or `0077` |

The username and group in the examples are placeholders. A normal user cannot ordinarily transfer ownership to another Linux user. Do not change real users, groups or system files, and do not use sudo for this lab.

`umask` removes bits from a program's requested initial mode. With the common requests 666 for files and 777 for directories, mask 022 produces 644/755; mask 077 produces 600/700. It does not change existing files. Practice only in a subshell so your original terminal mask stays unchanged:

```bash
( umask 077; umask )
```

Expected: `0077`.

## Real-world server and EC2 examples

| Situation | What to check | Why |
| --- | --- | --- |
| A deployment script says permission denied | `ls -l deploy.sh`; `stat -c '%a %A' deploy.sh` | Check whether the intended service user can execute it; never blindly use 777 |
| A web app cannot read config | Inspect the config owner/group and parent directory permissions | The service identity needs reading and directory traversal, not public write access |
| A container cannot write its data directory | Compare container UID/GID to the volume owner | Container users still have Linux permissions; use the intended non-root identity |
| EC2 SSH rejects a private key | Inspect local key mode; AWS recommends owner read-only (400) | Do not expose a key to group or others; see [EC2 connection prerequisites](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/connection-prereqs-general.html) |

Practise the EC2 key permission concept using **synthetic data only**, not a real key:

```bash
demo="$(mktemp -d)" &&
printf 'synthetic placeholder, NOT a key\n' > "$demo/key-example.txt" &&
chmod 400 "$demo/key-example.txt" &&
stat -c '%a %A' "$demo/key-example.txt"
```

Expected: `400 -r--------`. Remove the generated file and directory with `rm -i -- "$demo/key-example.txt"` then `rmdir -- "$demo"` only after checking the path. Do not initiate an AWS connection for this lab. SSH private key storage is distinct from AWS IAM and security groups.

## Mini project: Linux File Permission Manager

```text
Start
  -> unique private temporary workspace
  -> create synthetic config, notes, scripts, directory
  -> chmod explicit fixture modes
  -> stat actual numeric and symbolic permissions
  -> report unsafe files using bit masks
  -> demonstrate direct execution
  -> clean up (or retain only with --keep)
```

From the repository root:

```bash
bash labs/day-02-linux-permissions/permission_manager.sh
bash labs/day-02-linux-permissions/test_permission_manager.sh
```

Representative output (workspace and identity vary):

```text
MODE private-dir 700 drwx------
MODE notes.txt 644 -rw-r--r--
MODE private.conf 600 -rw-------
SAFE private.conf: matches this lab policy
MODE exposed.conf 644 -rw-r--r--
UNSAFE exposed.conf: group or others have access to private data
MODE writable.txt 666 -rw-rw-rw-
UNSAFE writable.txt: group or others can modify it
MODE run-demo.sh 755 -rwxr-xr-x
DIRECT_EXEC_BLOCKED
SCRIPT_RAN
PERMISSION_CHECKS_PASSED
CLEANUP_OK
```

### How the Bash script works

1. `set -euo pipefail` stops on many unexpected errors. Argument validation accepts only `--keep` or help.
2. `umask 077` starts new files private. `mktemp -d` gives the script its own unique directory. An exit trap removes it even if a command fails; `--keep` retains it only after success.
3. `printf` writes harmless data; `chmod` applies the planned modes exclusively to these fixtures.
4. `whoami` and `id -gn` report the running user and primary group. `stat` reports the actual modes, not hardcoded expected values.
5. Bash interprets octal modes using `8#`. The mask `077` tests group/other access for private fixtures; `022` tests group/other write access generally. The policy is local to these examples (some shared collaboration directories legitimately need group write).
6. The script directly invokes its two sample scripts. A non-executable script cannot be directly launched; however, `bash script.sh` can still read it, so removing execute permission alone does not prevent someone with read access from interpreting the file.
7. Successful completion prints `PERMISSION_CHECKS_PASSED`; the default run then prints `CLEANUP_OK`.

To inspect the generated fixtures yourself:

```bash
bash labs/day-02-linux-permissions/permission_manager.sh --keep
```

Copy the specific `KEPT_WORKSPACE` path into a quoted `cd` command and use `ls -l` or `stat`. The script prints an interactive cleanup command for that path. Do not reuse it for other directories.

## Practice and interview preparation

- [Five hands-on exercises and separate solutions](exercises.md)
- [Five interview questions and self-check](interview-questions.md)
- Personal learning remains **Not yet evidenced** until you independently run the exercises and explain their results.

## Verification and limitations

Locally verified January 1, 2027 as a non-root Linux user (UID 1000):

```bash
bash -n labs/day-02-linux-permissions/permission_manager.sh
bash -n labs/day-02-linux-permissions/test_permission_manager.sh
bash labs/day-02-linux-permissions/test_permission_manager.sh
bash labs/day-01-linux-filesystem/test_filesystem_lab.sh
```

Both syntax checks succeeded; all six Day 02 test groups passed:

- Default run and automatic cleanup.
- Real fixture creation, numeric and symbolic modes (including a path with spaces and a restrictive caller umask).
- Safe and insecure mode detection.
- Actual direct execution and rejection of non-executable script.
- Invalid arguments, help and no unwanted workspace.
- External sentinel file contents and permissions unchanged.

The entire test harness also passed with a restrictive caller umask (0777) after setting its own private umask. All five exercise solutions were executed independently in a fresh synthetic workspace; the documented mode changes, direct-execution denial and unsafe-file search matched the results. Day 01 regression test also passed. These tests validate the reference implementation, not your personal understanding or every possible Linux security configuration.

## Security, cleanup and troubleshooting

- Never use real private keys, passwords or configuration secrets for these examples.
- The generated directory is private even when an example file is deliberately insecure. No system file, user or group is modified.
- Do not use `chmod 777` to fix a permission error. Identify the required user/group/access first.
- For an execution error on a correctly executable fixture, check that the temporary filesystem permits execution. Use an executable Linux filesystem under your own home if the default temporary filesystem is mounted with `noexec`; for example, choose a new private scratch directory and pass it as `TMPDIR`, then clean it up after the lab.
- If WSL reports unexpected modes on a Windows-mounted drive, clone the repo into your Ubuntu home directory instead.
- If `chown` reports “Operation not permitted”, confirm the owner and intended service identity rather than escalating; normal users cannot transfer ownership to another account. For a legitimate assigned group, inspect `id -Gn` first.
- Default cleanup is automatic. If you used `--keep`, inspect the path and use the script's printed cleanup command.

## Learning resources

- [GNU file permissions](https://www.gnu.org/software/coreutils/manual/html_node/File-permissions.html)
- [GNU Bash manual](https://www.gnu.org/software/bash/manual/)
- [Day 01 filesystem fundamentals](../day-01-linux-filesystem/README.md)
- [Daily progress tracker](../../PROGRESS.md)
