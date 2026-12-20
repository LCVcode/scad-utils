#!/usr/bin/env python3
"""Check source-relative OpenSCAD use/include paths throughout this repository.

Run: python3 validate-imports.py
Exit status: 0 if all imports resolve, 1 for invalid imports or unreadable files.
This checks library directives, not geometry assets loaded with import().
"""

import os
import re
import sys
from collections.abc import Generator
from pathlib import Path

# Match comments and strings before identifiers so their contents are ignored.
TOKEN = re.compile(
    r'//[^\n]*|/\*.*?\*/|"(?:\\.|[^"\\])*"|'
    r"\b(?:use|include)\b|[A-Za-z_$][A-Za-z0-9_$]*|[^\s]",
    re.DOTALL,
)
TRIVIA = re.compile(r"(?:\s|//[^\n]*|/\*.*?\*/)*", re.DOTALL)
TARGET = re.compile(r"<([^>]*)>")


def imports(source: str) -> Generator[tuple[int, str, str | None], None, None]:
    """Yield line, directive, and target (None for a malformed directive)."""
    end = 0
    for token in TOKEN.finditer(source):
        if token.start() < end or token.group() not in {"use", "include"}:
            continue
        start = TRIVIA.match(source, token.end())
        assert start is not None
        target = TARGET.match(source, start.end())
        line = source.count("\n", 0, token.start()) + 1
        if target is None:
            yield line, token.group(), None
        else:
            end = target.end()
            yield line, token.group(), target[1]


def validate(root: Path) -> tuple[int, int, list[str]]:
    """Return file count, import count, and all diagnostics in stable order."""
    files = 0
    count = 0
    errors: list[str] = []

    def walk_error(error: OSError) -> None:
        errors.append(f"{error.filename}: cannot scan directory: {error.strerror}")

    for directory, dirs, names in os.walk(root, onerror=walk_error):
        dirs[:] = sorted(d for d in dirs if d not in {".git", ".venv", "__pycache__"})
        for name in sorted(names):
            if not name.endswith(".scad"):
                continue
            files += 1
            path = Path(directory) / name
            label = path.relative_to(root).as_posix()
            try:
                source = path.read_text(encoding="utf-8-sig")
            except (OSError, UnicodeError) as error:
                errors.append(f"{label}: cannot read file: {error}")
                continue
            for line, directive, target in imports(source):
                count += 1
                prefix = f"{label}:{line}: {directive}"
                if target is None:
                    errors.append(f"{prefix}: expected <path>")
                elif not target or not (path.parent / target).is_file():
                    errors.append(f"{prefix} <{target}>: target is not a file")
    return files, count, errors


def main() -> int:
    root = Path(__file__).resolve().parent
    files, count, errors = validate(root)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        print(f"FAILED: {len(errors)} error(s) in {files} SCAD files.", file=sys.stderr)
        return 1
    print(f"OK: {count} imports resolve across {files} SCAD files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
