#!/usr/bin/env bash
# Exercise the public command-line interface and inspect actual files.
set -euo pipefail
# The test harness must also start with a usable private workspace.
umask 077
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
lab="$script_dir/permission_manager.sh"
root="$(mktemp -d "${TMPDIR:-/tmp}/cloud-day02-test.XXXXXXXX")"
trap 'rm -rf -- "$root"' EXIT
export TMPDIR="$root/lab spaces"
mkdir -- "$TMPDIR"
sentinel="$root/outside.txt"
printf 'do not change\n' > "$sentinel"
chmod 640 -- "$sentinel"
before="$(stat -c '%a' -- "$sentinel")"
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
has() { grep -Fxq -- "$1" <<< "$output" || fail "missing: $1"; }
assert_empty() { [[ -z "$(find "$TMPDIR" -mindepth 1 -print -quit)" ]] || fail 'workspace not empty'; }
mode() {
  [[ -e "$1" ]] || fail "missing fixture: $1"
  [[ "$(stat -c '%a' -- "$1")" == "$2" ]] || fail "unexpected permissions: $1"
}

output="$(bash "$lab")"
has 'PERMISSION_CHECKS_PASSED'
has 'CLEANUP_OK'
assert_empty
printf 'PASS: default run and automatic cleanup\n'

# Deliberately use a restrictive caller umask; the lab controls its modes.
output="$(umask 0777; bash "$lab" --keep)"
workspace="$(sed -n 's/^KEPT_WORKSPACE=//p' <<< "$output")"
[[ "$workspace" == "$TMPDIR"/cloud-day02.* && -d "$workspace" ]] || fail 'retained path'
mode "$workspace" 700
mode "$workspace/private-dir" 700
mode "$workspace/notes.txt" 644
mode "$workspace/private.conf" 600
mode "$workspace/exposed.conf" 644
mode "$workspace/writable.txt" 666
mode "$workspace/run-demo.sh" 755
mode "$workspace/blocked-demo.sh" 600
[[ "$(cat -- "$workspace/private.conf")" == MODE=practice ]] || fail 'configuration contents'
has 'MODE private.conf 600 -rw-------'
has 'MODE run-demo.sh 755 -rwxr-xr-x'
printf 'PASS: real fixture creation, modes and symbolic output\n'

has 'UNSAFE exposed.conf: group or others have access to private data'
has 'UNSAFE writable.txt: group or others can modify it'
has 'SAFE private.conf: matches this lab policy'
has 'SAFE notes.txt: matches this lab policy'
printf 'PASS: safe and insecure permission detection\n'

has 'DIRECT_EXEC_BLOCKED'
has 'SCRIPT_RAN'
[[ "$("$workspace/run-demo.sh")" == SCRIPT_RAN ]] || fail 'executable script'
if "$workspace/blocked-demo.sh" >/dev/null 2>&1; then fail 'non-executable script ran'; fi
printf 'PASS: actual direct execution behavior\n'

rm -rf -- "$workspace"
for arg in --bad ''; do
  if bash "$lab" "$arg" >/dev/null 2>&1; then fail 'invalid argument accepted'; else [[ $? == 2 ]] || fail 'invalid exit code'; fi
done
if bash "$lab" --keep extra >/dev/null 2>&1; then fail 'extra argument accepted'; else [[ $? == 2 ]] || fail 'extra argument exit code'; fi
[[ "$(bash "$lab" --help)" == Usage:* ]] || fail 'help'
assert_empty
printf 'PASS: invalid arguments, help, and no unwanted workspace\n'

[[ "$(stat -c '%a' -- "$sentinel")" == "$before" && "$(cat -- "$sentinel")" == 'do not change' ]] || fail 'outside file changed'
printf 'PASS: external sentinel contents and permissions unchanged\n'
