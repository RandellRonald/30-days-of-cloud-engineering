#!/usr/bin/env bash
# Day 02: permissions on isolated, synthetic files only.
set -euo pipefail

usage() {
  printf 'Usage: bash %s [--keep]\n' "$0"
  printf 'Demonstrate file permissions in a disposable lab directory.\n'
}

keep=false
if (( $# > 1 )); then usage >&2; exit 2; fi
case "${1-}" in
  '') if (( $# != 0 )); then usage >&2; exit 2; fi ;;
  --keep) keep=true ;;
  --help|-h) usage; exit 0 ;;
  *) usage >&2; exit 2 ;;
esac

# New files begin private. Explicit chmod below sets only the lab fixtures.
umask 077
workspace="$(mktemp -d "${TMPDIR:-/tmp}/cloud-day02.XXXXXXXX")"
cleanup() {
  local result=$?
  if [[ "$keep" == true && "$result" == 0 ]]; then
    return
  fi
  rm -rf -- "$workspace"
  printf 'CLEANUP_OK\n'
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Print real Linux permission bits. The policy is intentionally limited
# to these examples: public files may be readable, private configs may not.
report_permission() {
  local path=$1 kind=$2 mode bits
  mode="$(stat -c '%a' -- "$path")"
  bits=$((8#$mode))
  printf 'MODE %s %s %s\n' "${path##*/}" "$mode" "$(stat -c '%A' -- "$path")"
  if [[ "$kind" == private ]] && (( (bits & 077) != 0 )); then
    printf 'UNSAFE %s: group or others have access to private data\n' "${path##*/}"
  elif (( (bits & 022) != 0 )); then
    printf 'UNSAFE %s: group or others can modify it\n' "${path##*/}"
  else
    printf 'SAFE %s: matches this lab policy\n' "${path##*/}"
  fi
}

printf 'WORKSPACE=%s\n' "$workspace"
printf 'USER=%s\n' "$(whoami)"
printf 'GROUP=%s\n' "$(id -gn)"
printf 'UMASK=%s\n' "$(umask)"
mkdir -- "$workspace/private-dir"
printf 'Synthetic public documentation\n' > "$workspace/notes.txt"
printf 'MODE=practice\n' > "$workspace/private.conf"
printf 'MODE=practice\n' > "$workspace/exposed.conf"
printf 'Synthetic shared note\n' > "$workspace/writable.txt"
printf '#!/usr/bin/env bash\nprintf "SCRIPT_RAN\\n"\n' > "$workspace/run-demo.sh"
cp -- "$workspace/run-demo.sh" "$workspace/blocked-demo.sh"

chmod 700 -- "$workspace/private-dir"
chmod 644 -- "$workspace/notes.txt" "$workspace/exposed.conf"
chmod 600 -- "$workspace/private.conf" "$workspace/blocked-demo.sh"
chmod 666 -- "$workspace/writable.txt"
chmod 755 -- "$workspace/run-demo.sh"

report_permission "$workspace/private-dir" private
report_permission "$workspace/notes.txt" public
report_permission "$workspace/private.conf" private
report_permission "$workspace/exposed.conf" private
report_permission "$workspace/writable.txt" public
report_permission "$workspace/run-demo.sh" public
report_permission "$workspace/blocked-demo.sh" private

# Invoke directly, not via bash: bash file.sh can read a non-executable file.
if "$workspace/blocked-demo.sh" >/dev/null 2>&1; then
  printf 'ERROR: non-executable script ran directly\n' >&2
  exit 1
fi
printf 'DIRECT_EXEC_BLOCKED\n'
"$workspace/run-demo.sh"
printf 'PERMISSION_CHECKS_PASSED\n'
if [[ "$keep" == true ]]; then
  printf 'KEPT_WORKSPACE=%s\n' "$workspace"
  printf 'After inspection, remove only the generated workspace: rm -ri -- %q\n' "$workspace"
fi
