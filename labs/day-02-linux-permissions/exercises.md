# Day 02: Independent exercises

Use a normal user in Ubuntu/WSL. Do not use sudo or actual credentials. Start with a new practice directory:

```bash
practice="$(mktemp -d "$HOME/cloud-day02-practice.XXXXXXXX")"
cd "$practice"
printf 'Hello Linux\n' > notes.txt
printf 'MODE=practice\n' > private.conf
printf 'Synthetic data\n' > shared.txt
mkdir personal
```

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
2.
   ```bash
   chmod 644 notes.txt
   stat -c '%a %A' notes.txt
   chmod u+x notes.txt
   stat -c '%a %A' notes.txt
   ```
   Expected 644 then 744. Only the owner execute bit is added.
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
   Expected modes 600, 700, 600.
5.
   ```bash
   chmod 666 shared.txt
   find . -type f -perm /022 -print
   chmod 644 shared.txt
   find . -type f -perm /022 -print
   ```
   Expected `./shared.txt` initially (possibly other files you created with group/other write access); that file disappears from the results after chmod. This GNU find syntax matches either group or other write.
</details>

## Independent challenge

Without looking at the reference, create `deploy.sh` and `config.conf` inside your practice workspace. Set permissions so only you can run/modify the script and read/change the config. Use `stat` to prove both modes and explain why they differ.

## Cleanup

After verifying that `practice` is the exact directory created above, leave the directory and use interactive removal:

```bash
cd "$HOME"
printf '%s\n' "$practice"
rm -ri -- "$practice"
```
