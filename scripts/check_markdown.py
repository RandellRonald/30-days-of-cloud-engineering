#!/usr/bin/env python3
"""Check Markdown fences, repository-local links, and ordinary heading anchors.

This is intentionally an offline sanity check, not a full CommonMark parser.
External URLs are never fetched. Fenced examples and inline code are ignored.
"""

import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

FENCE = re.compile(r"^\s*(?:>\s*)?(" + "\x60" + r"{3,}|~{3,})(.*)$")
HEADING = re.compile(r"^\s{0,3}#{1,6}\s+(.+?)\s*#*\s*$")
INLINE_LINK = re.compile(
    r"!?\[[^\]\n]*\]\((?:<([^>\n]+)>|((?:\\.|[^)\s])+))"
    r"""(?:\s+["'][^"']*["'])?\)"""
)
REFERENCE_LINK = re.compile(r"^\s{0,3}\[[^\]\n]+\]:\s*(?:<([^>]+)>|(\S+))")
INLINE_CODE = re.compile(r"(" + "\x60" + r"+).*?\1")
HTML_ANCHOR = re.compile(r"""<a\s+[^>]*(?:id|name)\s*=\s*["']([^"']+)["']""", re.I)


def prose_lines(text):
    """Return numbered lines outside code fences and any unterminated fence."""
    lines = []
    fence = None
    for number, line in enumerate(text.splitlines(), 1):
        match = FENCE.match(line)
        if fence:
            if match and match[1][0] == fence[0] and len(match[1]) >= fence[1]:
                if not match[2].strip():
                    fence = None
            continue
        if match:
            fence = (match[1][0], len(match[1]), number)
        else:
            lines.append((number, line))
    return lines, fence


def heading_anchors(path):
    anchors = set()
    counts = {}
    lines, _ = prose_lines(path.read_text(encoding="utf-8"))
    for _, line in lines:
        anchors.update(HTML_ANCHOR.findall(line))
        match = HEADING.match(line)
        if not match:
            continue
        heading = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", match[1])
        slug = re.sub(r"[^\w\s-]", "", heading.lower(), flags=re.UNICODE)
        slug = re.sub(r"\s", "-", slug.strip())
        count = counts.get(slug, 0)
        counts[slug] = count + 1
        anchors.add(slug if count == 0 else f"{slug}-{count}")
    return anchors


def destinations(line):
    line = INLINE_CODE.sub("", line)
    for match in INLINE_LINK.finditer(line):
        yield match[1] or match[2]
    reference = REFERENCE_LINK.match(line)
    if reference:
        yield reference[1] or reference[2]


def check_document(path, repository):
    errors = []
    display_path = path.relative_to(repository)
    lines, fence = prose_lines(path.read_text(encoding="utf-8"))
    if fence:
        errors.append(f"{display_path}:{fence[2]}: unterminated code fence")

    for number, line in lines:
        for destination in destinations(line):
            try:
                parts = urlsplit(destination)
            except ValueError:
                errors.append(f"{display_path}:{number}: malformed link {destination}")
                continue
            if parts.scheme or parts.netloc:
                continue
            local_path = unquote(parts.path)
            if not local_path:
                target = path
            elif local_path.startswith("/"):
                target = repository / local_path.lstrip("/")
            else:
                target = path.parent / local_path
            target = target.resolve()
            if not target.is_relative_to(repository):
                errors.append(f"{display_path}:{number}: link escapes repository: {destination}")
            elif not target.exists():
                errors.append(f"{display_path}:{number}: missing local target: {destination}")
            elif parts.fragment and target.is_file() and target.suffix.lower() == ".md":
                if unquote(parts.fragment) not in heading_anchors(target):
                    errors.append(f"{display_path}:{number}: missing Markdown anchor: {destination}")
    return errors


def main():
    repository = Path(__file__).resolve().parents[1]
    # Include new, unignored documents during local pre-commit checks as well
    # as tracked Markdown in CI. Dependency/build directories stay ignored.
    result = subprocess.run(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", "*.md"],
        cwd=repository,
        check=True,
        stdout=subprocess.PIPE,
    )
    paths = sorted(set(result.stdout.decode().split("\0")) - {""})
    findings = []
    for name in paths:
        path = repository / name
        if path.is_file():
            findings.extend(check_document(path, repository))
    if findings:
        print("\n".join(findings), file=sys.stderr)
        return 1
    print(f"Markdown local links and fences passed ({len(paths)} documents).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
