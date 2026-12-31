# Day 01: Linux filesystem fundamentals

**Status:** Reference lab verified locally on December 31, 2026. **Your practice:** Not yet evidenced.

## Goal

Use a Linux shell to identify your current directory, navigate folders, inspect files, create a simple directory tree, copy and move a file, and clean up safely. Cloud engineers use these skills when investigating servers, reading logs, managing configuration files, and diagnosing deployments.

## Prerequisites

Ubuntu Linux or WSL2 Ubuntu, Bash, and standard Linux commands. No AWS account, administrator privileges, Docker, or paid services needed.

## Learn the commands

| Command | Meaning | Example |
| --- | --- | --- |
| `pwd` | Print current working directory | `pwd` |
| `ls -la` | List files including hidden entries | `ls -la` |
| `cd` | Change directories | `cd "$HOME"` |
| `mkdir -p` | Create nested directories | `mkdir -p project/config` |
| `touch` | Create an empty file or update its timestamp | `touch notes.txt` |
| `cat` | Display text from a file | `cat notes.txt` |
| `cp` | Copy files | `cp notes.txt copy.txt` |
| `mv` | Move or rename files | `mv copy.txt moved.txt` |
| `find` | Locate files and directories | `find . -type f` |
| `rm -i` | Ask before removing a file | `rm -i moved.txt` |

Paths starting with `/` are absolute; `./` refers to your current directory; `../` refers to its parent; `~` expands to your home directory.

## Run the reference lab

From the repository root:

```bash
bash labs/day-01-linux-filesystem/filesystem_lab.sh
bash labs/day-01-linux-filesystem/test_filesystem_lab.sh
```

The reference script creates a uniquely named temporary directory using `mktemp -d`. It writes a sample configuration and note, copies and moves the note, verifies file contents, prints the resulting paths, and automatically removes **only its own generated workspace**.

Expected markers:

```text
FILE_CHECKS_PASSED
CLEANUP_OK
PASS: basic run, cleanup, help and invalid argument
```

To inspect the temporary files at your own pace:

```bash
bash labs/day-01-linux-filesystem/filesystem_lab.sh --keep
```

The script prints the retained directory and a cleanup command. Inspect it first, then delete only the specific temporary directory you created.

## Your independent exercise

Do this yourself **without running the reference script**:

1. Create `~/cloud-learning/day01-practice/` with `config/` and `logs/` subdirectories.
2. Create `config/app.conf` with the line `mode=practice`.
3. Copy that file into `logs/`, then rename the copy to `configuration-backup.txt`.
4. Use `pwd`, `ls -la`, `cat`, and `find` to inspect and verify your files.
5. Record your commands and **sanitized** output in your private notes. Explain why `../` and absolute paths behave differently.

Do not commit generated practice files or screenshots with private paths.

## Five interview questions

1. What is the difference between an absolute and relative path?
2. What does `ls -la` show that `ls` can hide?
3. How does `mkdir -p` differ from plain `mkdir`?
4. What is the difference between `cp` and `mv`?
5. Why is `rm -rf` dangerous when used with an unverified path?

**Self-check:** Without looking up the answer, explain how to display your present directory, create nested folders, and find all files beneath a directory.

## Verification and limitations

On December 31, 2026, the reference scripts passed `bash -n`, a basic run, automatic-cleanup verification, a help check and an invalid-argument check in the execution sandbox. The reference script is local only and does not contact cloud services. These checks **do not prove** it works on your machine or that you have mastered the topic.

## Cleanup and security

The default run automatically removes its unique temporary workspace. Never run destructive commands on system directories, and never copy credentials into example files. No credentials, network access, or cloud charges are involved.
