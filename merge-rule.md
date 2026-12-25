# Merge rule: Ramble

What decides whether a change may merge to `main`, in one place, in a form a script can check. Written 2026-12-25 from what GitHub enforces today. ADR 0010 in the code repo (`docs/adr/0010-agent-workflow.md`) is still the decision record; this file is its current state. Check it against GitHub with:

```bash
~/.claude/bin/rule-drift --rule ~/Workspace/ramble-pm/merge-rule.md
```

To also list changes that merged without Dave's read since the one-lane rule began (slower: one request per merged PR):

```bash
~/.claude/bin/rule-drift --rule ~/Workspace/ramble-pm/merge-rule.md --unread-since 2026-11-05
```

## The rule

- **One lane.** Every unit merges to `main` when every required check passes. Agents queue auto-merge as the App; nothing merges with a check failing.
- **Tier decides who reads.** A unit's tier is `review: standard` or `review: critical` in `docs/plan/units.yaml`, read from the base branch, so a PR cannot pick its own. 86 units are standard and 61 critical.
- **Critical units need Dave's read.** The `human-read` check passes at once for a standard unit. For a critical unit it passes only when Dave's latest deciding review approves the PR's current head; a new push sends it back to waiting.
- **Protected paths.** A unit PR that touches any of these fails `scope-manifest`, and Dave merges it: `.github/`, `.claude/`, `CLAUDE.md`, `scripts/merge-desk/`, `docs/adr/`, `docs/plan/`, `eslint.config*`, `tsconfig*`, `.gitleaks*`, `vitest.config*`, `knip.json`, `playwright.config*`, `scripts/test-size`.
- **Dave only:** deploys and production promotion, rulesets, the App, secrets, merges with bypass, and changes to this rule.

## The checks, for the script

```json
{
  "repo": "defaultdave/ramble",
  "branch": "main",
  "required": [
    "scope-manifest",
    "review-agent",
    "qa-agent",
    "spec-compliance",
    "architecture-audit",
    "human-read",
    "db",
    "format:check",
    "lint",
    "typecheck",
    "test",
    "build",
    "knip",
    "e2e",
    "storybook",
    "gitleaks",
    "analyze (javascript-typescript)"
  ],
  "owner_read_check": "human-read",
  "owner": "defaultdave",
  "merge": "agent",
  "other_protected_branches": []
}
```

The first six come from the merge desk (`scope-manifest` and `human-read` from GitHub Actions, the four agent checks from the App). The rest are CI jobs.
