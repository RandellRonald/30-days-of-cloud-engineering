# Day 02: Interview preparation

Try answering each question in your own words before revealing the answers.

1. What is the difference between the owner, group and others on a Linux file?
2. What does `chmod 755 script.sh` mean? How is it different from `chmod 644 notes.txt`?
3. How do `chmod`, `chown` and `chgrp` differ?
4. Why should an SSH private key or sensitive configuration generally have mode 600?
5. What does `umask 077` do for newly created files and directories?

<details>
<summary>Check your answers</summary>

1. The owner is the assigned user; the group is the assigned group; others are accounts that are neither the owner nor in that group. The applicable class controls access.
2. 755 gives the owner read/write/execute and group/others read/execute; 644 gives owner read/write and group/others read only.
3. chmod changes permission bits; chown changes ownership; chgrp changes the assigned group, subject to authorization.
4. 600 gives owner read/write and no group/other access. SSH clients may reject private keys with overly broad modes. This is not encryption and does not prevent privileged access.
5. A mask of 077 removes all group and other permission bits from the requested initial mode. Typical new file mode is 600 and directory mode 700.

</details>

## Short assessment

Without reading answers, decode `-rw-r-----`, give its numeric value, and explain which access changes when it becomes 600. Then demonstrate it using a synthetic file.
