#!/usr/bin/env python3
"""Count sentences in README.md main content (Udacity limit: 20).

Excluded: fenced code blocks, headings, the Stand-Out Suggestions section,
inline code spans and URLs. Each bullet / table-free line is prose.
"""
import re
import sys
from pathlib import Path

LIMIT = 20
path = Path(sys.argv[1] if len(sys.argv) > 1 else "README.md")
text = path.read_text()

text = re.split(r"^#{1,6}\s*Stand-?Out Suggestions.*$", text, flags=re.M | re.I)[0]
text = re.sub(r"```.*?```", " ", text, flags=re.S)
text = re.sub(r"`[^`]*`", "X", text)
text = re.sub(r"https?://\S+", "URL", text)
text = re.sub(r"^#{1,6}.*$", " ", text, flags=re.M)
text = re.sub(r"^\s*(?:[-*]|\d+\.)\s+", "", text, flags=re.M)
sentences = [s for s in re.split(r"(?<=[.!?])(?:\s+|$)", re.sub(r"\n+", " ", text)) if re.search(r"\w", s)]
print(f"README main-content sentences: {len(sentences)} (limit {LIMIT})")
if "-v" in sys.argv:
    for i, s in enumerate(sentences, 1):
        print(f"{i:2}. {s.strip()}")
sys.exit(0 if len(sentences) <= LIMIT else 1)
