#!/usr/bin/env bash
# Offline validation entry point for the learning repository.
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd -- "$repo_root"

for tool in bash shellcheck python3 git; do
  command -v "$tool" >/dev/null || {
    printf 'Missing required tool: %s\n' "$tool" >&2
    exit 1
  }
done

mapfile -d '' -t scripts < <(find labs scripts -type f -name '*.sh' -print0 | sort -z)
if (( ${#scripts[@]} == 0 )); then
  printf 'No shell scripts found.\n' >&2
  exit 1
fi
for script in "${scripts[@]}"; do
  printf 'Bash syntax: %s\n' "$script"
  bash -n "$script"
done

printf 'ShellCheck (%s scripts)\n' "${#scripts[@]}"
shellcheck -x -- "${scripts[@]}"

mapfile -d '' -t tests < <(find labs -type f -name 'test_*.sh' -print0 | sort -z)
if (( ${#tests[@]} == 0 )); then
  printf 'No lab regression tests found.\n' >&2
  exit 1
fi
for test_file in "${tests[@]}"; do
  printf 'Lab regression: %s\n' "$test_file"
  bash "$test_file"
done

python3 scripts/check_markdown.py
python3 -m unittest discover -s tests -v
printf 'All offline reference checks passed.\n'
