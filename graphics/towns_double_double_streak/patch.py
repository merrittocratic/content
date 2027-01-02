"""One-time spacing fix to build.py (delete after use)."""

from pathlib import Path

p = Path("graphics/towns_double_double_streak/build.py")
s = p.read_text()
a = '{17: (17.5, "right"), 18: (17.6, "left")}'
assert s.count(a) == 1
p.write_text(s.replace(a, '{17: (17.15, "right"), 18: (17.95, "left")}'))
