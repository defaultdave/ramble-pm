#!/bin/bash
# Files the wave's tickets as GitHub issues and names each scenarios file after its issue number,
# which is where /senior --loop looks for it. Dave runs this; it creates issues under his login.
#
#   file-issues.sh            # show what would happen
#   file-issues.sh --go       # do it
#
# FW-01 already has an issue (#1049): its body is replaced with the ticket, no new issue is made.
# Run it once. A ticket whose scenarios file is already numbered is skipped.
set -euo pipefail
cd "$(dirname "$0")"
REPO=defaultdave/ramble
SCEN=../../scenarios
GO=${1:-}
LOG=issues.tsv

for ticket in tickets/FW-*.md; do
  label=$(basename "$ticket" | cut -d- -f1,2)          # FW-01
  title=$(head -1 "$ticket" | sed 's/^# //')
  if [ ! -f "$SCEN/$label.md" ]; then
    echo "$label: scenarios already numbered or missing; skipped"
    continue
  fi
  if [ "$GO" != "--go" ]; then
    echo "$label: would file \"$title\" and rename $SCEN/$label.md"
    continue
  fi
  if [ "$label" = "FW-01" ]; then
    number=1049
    gh issue edit "$number" --repo "$REPO" --title "$title" --body-file "$ticket" >/dev/null
  else
    url=$(gh issue create --repo "$REPO" --title "$title" --body-file "$ticket")
    number=${url##*/}
  fi
  mv "$SCEN/$label.md" "$SCEN/$number.md"
  printf '%s\t%s\t%s\n' "$label" "$number" "$title" >> "$LOG"
  echo "$label: #$number $title"
done
