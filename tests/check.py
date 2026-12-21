"""Check the planning documents and the arithmetic in The Crossing."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
for doc in root.rglob("*.md"):
    if "state" in doc.parts or ".git" in doc.parts:
        continue
    for link in re.findall(r"\]\(([^)#]+)", doc.read_text(encoding="utf8")):
        if "://" not in link:
            assert (doc.parent / link).is_file(), (doc, link)


def run(guard, road, food=3):
    damaged = False
    trace = []
    for turn, (post, path) in enumerate(zip(guard, road), 1):
        damaged |= turn == 3 and post != "F"
        closed = 2 <= turn <= 5 and post != "B"
        delivery = (0 if closed else 4) if path == "B" else (1 if damaged else 2)
        food = min(6, food + delivery - 2 - (post != "W"))
        if food < 0:
            trace.append("Hunger")
            break
        trace.append(str(food))
    return trace


# B = bridge, F = farms, W = withdrawal, R = ridge
orders = [("BBBBBB", "BBBBBB"), ("BBFBBB", "BBRBBB"),
          ("BFFFFB", "BRRRRB"), ("BWWWWW", "BRRRRB"), ("FFFFFF", "BBBBBB")]
paper = (root / "docs/crossing.md").read_text(encoding="utf8")
rows = [line for line in paper.splitlines() if re.match(r"^\| [^|]+ \| 4 \|", line)]
assert len(rows) == len(orders)
for row, pair in zip(rows, orders):
    shown = [v.strip() for v in row.split("|")[2:8] if v.strip()]
    assert run(*pair) == shown, (pair, shown, run(*pair))
assert run(*orders[1], food=0)[-1] == "4"
print("Local links, five turn traces and low-reserve replay passed.")
