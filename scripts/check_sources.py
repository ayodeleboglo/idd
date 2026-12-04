#!/usr/bin/env python3
"""Fail when a URL in docs/, rules/ or model/ has no row in the source register.

WHY: the register is only a control if it is checked. A reviewer reading a diff
cannot tell whether a link was registered three commits ago or never; this can.

WHAT IS CHECKED: absolute http(s) URLs in markdown under docs/, rules/ and
model/. Exempt: links to this repository, badges, localhost, and the handful of
tooling sites a README needs to explain how to run things. Exemptions are listed
here, in code, so adding one is a visible decision.

WHAT IS NOT CHECKED: whether the source says what the document claims. That is
what review is for. This checks registration, not truth.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REGISTER = ROOT / "docs" / "architecture" / "sources.md"
SCAN_DIRS = ["docs", "rules", "model"]

# URLs that are not evidence and never need a source row.
EXEMPT_SUBSTRINGS = (
    "github.com/ayodeleboglo/idd",
    "github.com/[org",  # ONBOARDING placeholder, not a source
    "localhost",
    "127.0.0.1",
    "conventionalcommits.org",
    "keepachangelog.com",
    "semver.org",
    "docs.docker.com",
    "eihab.org",  # registered as S1; kept exempt because it also appears in prose
)
EXEMPT_PATTERNS = (re.compile(r"github\.com/\[org\]/\[repo\]"),)

URL_RE = re.compile(r"https?://[^\s\)\]|>\"']+")


def urls_in(path: Path) -> set[str]:
    text = path.read_text(encoding="utf-8", errors="ignore")
    found = set()
    for raw in URL_RE.findall(text):
        url = raw.rstrip(".,;:")
        if any(x in url for x in EXEMPT_SUBSTRINGS):
            continue
        if any(p.search(url) for p in EXEMPT_PATTERNS):
            continue
        found.add(url)
    return found


def main() -> int:
    if not REGISTER.exists():
        print(f"FATAL: source register not found at {REGISTER}", file=sys.stderr)
        return 2

    register_text = REGISTER.read_text(encoding="utf-8")
    registered = {u.rstrip(".,;:") for u in URL_RE.findall(register_text)}

    missing: dict[str, list[str]] = {}
    checked = 0
    for dirname in SCAN_DIRS:
        for path in sorted((ROOT / dirname).rglob("*.md")):
            checked += 1
            for url in urls_in(path):
                if url not in registered:
                    missing.setdefault(url, []).append(str(path.relative_to(ROOT)))

    if missing:
        print("Unregistered source URLs. Add a row to docs/architecture/sources.md,")
        print("or the URL does not belong in the repository:\n")
        for url, files in sorted(missing.items()):
            print(f"  {url}\n    in {', '.join(files)}")
        print(f"\n{len(missing)} unregistered URL(s) across {checked} markdown file(s).")
        return 1

    print(f"Source register OK: every URL in {checked} files has a row.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
