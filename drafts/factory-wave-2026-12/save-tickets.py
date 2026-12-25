#!/usr/bin/env python3
"""Split a planner agent's report into ticket, scenario and note files.

  save-tickets.py <report or transcript file>...

A transcript (.jsonl, .output) is searched for the longest string holding the markers; the text
itself is never printed. Tickets and notes go beside this script; scenarios go to
ramble-pm/scenarios/, named by FW label until the issues are filed.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCENARIOS = HERE.parents[1] / "scenarios"
MARK = re.compile(r"^\s*=== (TICKET|SCENARIOS|NOTES) (FW-\d+)(?: (U-\S+))? ===\s*$", re.M)


def strings(node):
    if isinstance(node, str):
        yield node
    elif isinstance(node, dict):
        for value in node.values():
            yield from strings(value)
    elif isinstance(node, list):
        for value in node:
            yield from strings(value)


def report_text(path: Path) -> str:
    raw = path.read_text(errors="replace")
    best = raw if not raw.lstrip().startswith("{") else ""
    for line in raw.splitlines():
        try:
            record = json.loads(line)
        except json.JSONDecodeError:
            continue
        for text in strings(record):
            if "=== TICKET FW-" in text and len(MARK.findall(text)) >= len(MARK.findall(best)) and len(text) > len(best):
                best = text
    return best


def dedent(block: str) -> str:
    lines = block.strip("\n").splitlines()
    pad = min((len(l) - len(l.lstrip()) for l in lines if l.strip()), default=0)
    return "\n".join(l[pad:] for l in lines).strip() + "\n"


def main():
    for arg in sys.argv[1:]:
        text = report_text(Path(arg))
        marks = list(MARK.finditer(text))
        if not marks:
            print(f"{arg}: no markers found")
            continue
        units = {}
        for i, m in enumerate(marks):
            body = dedent(text[m.end(): marks[i + 1].start() if i + 1 < len(marks) else len(text)])
            kind, label, unit = m.groups()
            if unit:
                units[label] = unit
            if kind == "TICKET":
                out = HERE / "tickets" / f"{label}-{unit}.md"
            elif kind == "SCENARIOS":
                out = SCENARIOS / f"{label}.md"
            else:
                out = HERE / "notes" / f"{label}.md"
            out.parent.mkdir(parents=True, exist_ok=True)
            out.write_text(body)
            print(f"{out.relative_to(HERE.parents[1])}: {len(body.splitlines())} lines")


if __name__ == "__main__":
    main()
