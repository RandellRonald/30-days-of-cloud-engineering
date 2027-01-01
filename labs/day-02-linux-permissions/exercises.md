# Day 02: Independent exercises

Use a normal user in Ubuntu/WSL. Do not use sudo or actual credentials. Start with a new practice directory:

```bash
practice="$(umask 077; mktemp -d "$HOME/cloud-day02-practice.XXXXXXXX")" &&
cd -- "$practice" &&
( umask 077; printf 'Hello Linux\n' > notes.txt &&
printf 'MODE=practice\n' > private.conf &&
printf 'Synthetic data\n' > shared.txt &&
mkdir personal ) &&
printf 'Practice directory: %s\n' "$practice"
```

Only continue once the setup printed a practice directory. All sample files begin with mode 600. Your user/group names will vary.

## Try first

1. **Read permissions.** Use `whoami`, `id`, `groups` and `ls -l` to identify your account, primary group and file owner.
2. **Change permissions.** Set `notes.txt` to 644. Then add execute permission only to its owner. Verify numeric permissions before and after, and explain why the new permission does not make a plain text file a valid program.
3. **Understand numbers.** Create a small Bash script that prints `hello`. Set mode 755 and run it directly. Set mode 600 and try again. Explain which digits changed.
4. **Secure private data.** Give `private.conf` mode 600 and `personal/` mode 700. Confirm that their group and other permission bits are absent. In a subshell set umask 077, create `private-new.txt` and inspect its mode.
5. **Detect unsafe access.** Give `shared.txt` mode 666. Find regular files under the practice directory writable by group or others. Fix the file and rerun the search. Explain why world-writable files can be risky.

Record the commands and sanitized output in private notes. Do not commit generated files.

## Solutions (check after trying)

<details>
<summary>Show reference commands</summary>

1.
   ```bash
   whoami
   id
   groups
   ls -l
   stat -c '%a %A %U %G' notes.txt
   ```
   Example: `600 -rw------- learner learner`. Your actual username and group will differ. `id` displays numeric IDs; `ls -l` lists per-file details.
2.
   ```bash
   chmod 644 notes.txt
   stat -c '%a %A' notes.txt
   chmod u+x notes.txt
   stat -c '%a %A' notes.txt
   ```
   Expected `644 -rw-r--r--`, then `744 -rwxr--r--`. Only the owner execute bit is added. The execute bit is permission, not proof of a valid program.
3.
   ```bash
   printf '#!/usr/bin/env bash\nprintf "hello\\n"\n' > hello.sh
   chmod 755 hello.sh
   ./hello.sh
   chmod 600 hello.sh
   ./hello.sh
   ```
   First execution prints `hello`; second should report permission denied. A caller with read access can still use `bash hello.sh`.
4.
   ```bash
   chmod 600 private.conf
   chmod 700 personal
   stat -c '%a %A %n' private.conf personal
   ( umask 077; touch private-new.txt )
   stat -c '%a %A' private-new.txt
   ```
   Expected `600 -rw------- private.conf`, `700 drwx------ personal`, and `600 -rw-------`.
5.
   ```bash
   chmod 666 shared.txt
   find . -type f -perm /022 -print
   chmod 644 shared.txt
   find . -type f -perm /022 -print
   ```
   Expected `./shared.txt` initially and no output after the fix in a fresh practice directory. This GNU find syntax matches either group or other write.
</details>

## What the commands mean

- `mktemp -d` creates a unique directory instead of reusing existing files. `&&` runs the next command only after success.
- `printf` writes sample text with a newline; `>` writes it into the named file.
- `chmod u+x` adds execute permission to the owner; numeric chmod replaces the ordinary permission bits.
- `stat -c '...'` selects output fields; %a is numeric mode, %A symbolic mode, %U owner, %G group and %n filename.
- `./hello.sh` directly runs the script in the current directory; `touch` creates a file if missing.
- `find . -type f -perm /022 -print` prints regular files with either group-write or other-write bits.

## Independent challenge

Without looking at the reference, create `deploy.sh` and `config.conf` inside your practice workspace. Set permissions so only you can run/modify the script and read/change the config. Use `stat` to prove both modes and explain why they differ.

## Cleanup

After verifying that `practice` is the exact directory created above, leave the directory and use interactive removal:

```bash
cd "$HOME"
printf '%s\n' "$practice"
if [[ -n "${practice:-}" && "$practice" == "$HOME"/cloud-day02-practice.* && -d "$practice" ]]; then
  rm -ri -- "$practice"
else
  printf 'Not a verified practice directory; stopping.\n'
fi
```
