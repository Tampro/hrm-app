"""Checks store/listing.md against store limits. Run: python -I store/check_listing.py
Play: title 30, short 80, full 4000, whatsnew 500.
App Store: subtitle 30, keywords 100, promo 170, full 4000."""
import pathlib
import re
import sys

LIMITS = {"title": 30, "short": 80, "full": 4000, "whatsnew": 500, "subtitle": 30, "keywords": 100, "promo": 170}
text = (pathlib.Path(__file__).parent / "listing.md").read_text(encoding="utf-8")
bad = 0
parts = re.split(r"<!-- lang:(\w+) -->", text)
for lang, body in zip(parts[1::2], parts[2::2]):
    for name, value in re.findall(r"### (\w+)\n(.*?)(?=\n### |\Z)", body, re.S):
        value = value.strip()
        limit = LIMITS[name]
        ok = len(value) <= limit
        bad += not ok
        print(f"{lang:3} {name:9} {len(value):5}/{limit} {'ok' if ok else 'TOO LONG'}")
sys.exit(1 if bad else 0)
