#!/bin/bash
# Publishes one finished /senior --loop unit through Ramble's merge desk, as the App.
#
#   loop-publish.sh <worktree> <branch> <base> <body-file>
#
# In order: refuse unless all four agent verdicts are positive; push the branch; post the four
# verdicts as check runs on the pushed head; open the PR; queue auto-merge; and, for a critical
# unit, request the owner's review. Every GitHub write goes through scripts/merge-desk/ in the
# worktree, never through the owner's login.
#
# Checks are posted here and not when each verdict is written, because GitHub refuses a check run
# on a commit it has not received yet.
#
# LOOP_DRY_RUN=1 prints each write instead of making it.
set -euo pipefail

WT=${1:?worktree}; BRANCH=${2:?branch}; BASE=${3:?base}; BODY=${4:?body file}
REPO=defaultdave/ramble
VERDICTS="$WT/.team-verdicts"

run() {
  if [ "${LOOP_DRY_RUN:-}" = "1" ]; then printf 'DRY RUN:'; printf ' %q' "$@"; printf '\n'; else "$@"; fi
}
fail() { echo "loop-publish: $*" >&2; exit 1; }

cd "$WT"
[ "$(git branch --show-current)" = "$BRANCH" ] || fail "the worktree is on $(git branch --show-current), not $BRANCH"
[ -z "$(git status --porcelain)" ] || fail "the worktree has uncommitted changes"
[ -f "$BODY" ] || fail "no PR body at $BODY"

# The title is the unit's first commit subject, without the loop's round and issue suffixes.
BASE_REF=$BASE; git rev-parse -q --verify "origin/$BASE" >/dev/null && BASE_REF="origin/$BASE"
TITLE=$(git log --reverse --format=%s "$BASE_REF..HEAD" | head -1 | sed -E 's/, round [0-9]+$//; s/ \(#[0-9]+\)$//')
UNIT=$(printf '%s' "$TITLE" | sed -nE 's/^(U-[0-9]+[a-z]?): .*/\1/p')
[ -n "$UNIT" ] || fail "the first commit subject must start with a unit id and a colon: \"$TITLE\""

# The tier comes from units.yaml on the base branch, so a unit cannot pick its own.
# awk reads to the end: leaving early breaks the pipe, and pipefail then ends the script with 141.
TIER=$(git show "$BASE_REF:docs/plan/units.yaml" | awk -v id="$UNIT" '
  $1 == "-" && $2 == "id:" { inside = ($3 == id) }
  inside && !found && $1 == "review:" { print $2; found = 1 }')
[ -n "$TIER" ] || fail "$UNIT has no review tier in docs/plan/units.yaml on $BASE_REF"

# All four required agent checks must have a positive verdict file.
check_name() {
  case "$1" in
    review) echo review-agent ;; qa) echo qa-agent ;;
    spec-compliance) echo spec-compliance ;; architecture-audit) echo architecture-audit ;;
  esac
}
problems=()
for agent in review qa spec-compliance architecture-audit; do
  file="$VERDICTS/$agent.md"
  if [ ! -f "$file" ]; then problems+=("$agent: no verdict file"); continue; fi
  verdict=$(sed -nE 's/^[A-Z0-9_]+_VERDICT[[:space:]]*[:=][[:space:]]*([A-Z_]+).*/\1/p' "$file" | head -1)
  case "$verdict" in
    APPROVE|APPROVE_WITH_NITS|PASS) ;;
    *) problems+=("$agent: verdict is ${verdict:-missing}") ;;
  esac
done
[ ${#problems[@]} -eq 0 ] || fail "not published; $(IFS=';'; echo "${problems[*]}")"

SHA=$(git rev-parse HEAD)
echo "loop-publish: $UNIT ($TIER) $BRANCH at ${SHA:0:10}"

run bun scripts/merge-desk/agent-git.ts push "$BRANCH"
for agent in review qa spec-compliance architecture-audit; do
  run bun scripts/merge-desk/post-check.ts --name "$(check_name "$agent")" --sha "$SHA" --conclusion success --summary-file "$VERDICTS/$agent.md"
done

# A resumed unit may already have its PR; open one only when none is open for the branch.
EXISTING=""
if [ "${LOOP_DRY_RUN:-}" != "1" ]; then
  EXISTING=$(gh pr list --repo "$REPO" --head "$BRANCH" --state open --json number -q '.[0].number' 2>/dev/null || true)
fi
if [ -z "$EXISTING" ]; then
  run bun scripts/merge-desk/agent-git.ts pr "$BASE" "$TITLE" "$BODY"
else
  echo "loop-publish: PR #$EXISTING is already open for $BRANCH"
fi

run bun scripts/merge-desk/agent-git.ts automerge "$BRANCH"
if [ "$TIER" = "critical" ]; then
  run bun scripts/merge-desk/agent-git.ts review "$BRANCH"
  echo "loop-publish: critical unit; it merges once the owner approves this head"
fi
