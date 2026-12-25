# Factory wave: ten changes on Ramble

**Status:** draft for Dave, 2026-12-25. Nothing here has been started, filed or built.

## Purpose

Run ten real changes through the upgraded pipeline (`vig/docs/upgrades/2026-12-factory/`) and measure it. The changes are the test load; the product is the numbers at the end. Each change is small, real, and already known from the backlog, the last audit or QA.

## What "worked" means

| Measure | Target | Read from |
|---|---|---|
| Every unit has a ledger line with a cost | 10 of 10 | `ramble-pm/units-ledger.tsv` |
| Fix rounds per unit | median at most 2, none past 3 | ledger |
| Scenarios written before the build | every unit (some will be `none: <why>`) | `ramble-pm/scenarios/` file dates against branch cut |
| A scenario fails where the builder's own tests passed | counted, not targeted | qa verdicts |
| Standard units merged with no action from Dave | all of them | PR timelines |
| Critical units read in one packet | one packet, no repeat approval | `read-packet-<date>.md`, PR reviews |
| Drift check at each session start | exit 0 | hub reports |
| Dave's minutes | one line per sitting | `ramble-pm/owner-minutes.tsv` |
| Cost per unit | recorded; the last run's figure was about $17.90 per merged unit PR | ledger |

**Decision, Dave, 2026-12-25: run with these eight.** FW-10 runs as the dashboard-only slice. FW-05 runs last; it stops at review unless rule B16 gets an exception for share-image files.

## After the tickets were written (2026-12-25)

The planner checked every change against `main`. **Eight are ready to build; two are not.** Tickets are in `tickets/`, held-out scenarios in `ramble-pm/scenarios/`, the planner's notes on each in `notes/`.

| FW | Result | What changed from the table below |
|---|---|---|
| 1 | Ready, about 40 lines | The fix as filed would change behaviour. The ticket also skips the read when the filters match nothing or the date is out of range. It has four scenarios after all |
| 2 | Ready, about 30 lines | The route is confirmed in the code: `submit` pushes on "already confirmed" where the paid path replaces |
| 3 | **Not building** | IMG-2 is parked by your call of 2026-11-18 until the sizes are measured on a deployment with real photos, and it may make phones download more on the experience page |
| 4 | Ready, about 340 lines | Cut to robots, an indexing switch (off by default), three sitemaps and canonicals. The crawler test in CI is a follow-up |
| 5 | Ready, about 260 lines, **one decision first** | Now depends on FW-04. Share images need inline styles, which rule B16 blocks; you would need to allow it for share-image files |
| 6 | Ready, about 170 lines | A server-rendered confirm step, no new client island |
| 7 | Ready, about 260 lines | Scoped to the article and legal forms. Whether the rich text body survives a refusal is unverified until it is built |
| 8 | **Not building** | No code change would make these reads follow B6 better. The remedy is an exemption in the standard, which is yours to write |
| 9 | Ready, about 110 lines | The race is confirmed and described. The session lock alone is not enough; an ops refund takes only the order lock |
| 10 | Ready, about 300 lines, **a cut** | Dashboard only: a person can see another host's dashboard but not manage that host. The full selector is about 400 lines |

Order now: 1, then 2 (pilot); 4, 6 and 9's build in parallel; 5 after 4; 7 after 6; 9 and 10 to you as one packet.

To bring the wave back to ten, candidates found while writing the tickets: the crawler test cut from FW-04; the `holdAgain` route in checkout, which pushes like FW-02's bug (unverified); home-module saves inside the row lock (U-076b, unchecked).

File the issues with `./file-issues.sh --go`. It replaces the body of #1049 for FW-01, creates seven issues, and renames each scenarios file to its issue number.

## The ten changes

Unit ids are the existing ones in `docs/plan/units.yaml`, so `scope-manifest` and `human-read` read the right tier with no change to protected files. The FW number is only this wave's label.

| FW | Unit | Change | Tier | Size | Scenarios | Source |
|---|---|---|---|---|---|---|
| 1 | U-032 | Zero-result suggestions are cached by the known filters, not the raw ones | standard | S | none (not visible to a guest) | open issue #1049 |
| 2 | U-047b | The second route to a dead checkout: two tabs on one order | standard | S | yes | found by qa on 2026-11-22, never ticketed |
| 3 | U-033 | The vertical card's `sizes` matches its real column on phones | standard | S | yes | parked issue #992 (IMG-2) |
| 4 | U-092 | Sitemaps, robots, and crawler checks | standard | M | yes | parked unit |
| 5 | U-042 | Structured data and share images | standard | M | yes | parked unit |
| 6 | U-076c | A confirm step before a legal document is published | standard | S | yes | wave 3 audit, dropped as low |
| 7 | U-076a | A refused ops form keeps the editor's unsaved text | standard | M | yes | wave 3 audit, residual |
| 8 | U-060 | Review reads take a `Caller` (rule B6) | standard | S | none (no behaviour change) | wave 3 audit, dropped as low |
| 9 | U-070 | Host cancel checks the impact fingerprint inside the session lock | critical | S | none (a race, covered by a db test) | wave 3 audit, dropped as low |
| 10 | U-067 | An owner of several hosts can choose which host they act as | critical | M | yes | wave 3 audit, "documented limitation" |

**Alternates,** if you would rather not build one of the above: the sign-in test that cannot catch the role tell (U-130, critical, test only); home-module saves settling inside the row lock (U-076b, standard); the review erasure step (U-044, standard, held for U-085 by your call of 2026-11-18).

**Not yet checked against the code.** Each row comes from the backlog or the audit file as written. Writing the tickets includes confirming each one still applies on `main`; one that does not is swapped for an alternate.

### Why these ten

| What the wave must exercise | Units |
|---|---|
| The smallest path end to end: ticket, loop, checks, auto-merge, ledger line | 1 |
| A scenario that can catch what the builder's tests miss | 2 (a known bug with a second route) |
| Scenarios that say `none`, and the loop going on without them | 1, 8, 9 |
| Scenarios on real pages, run on a test stack | 2 to 7, 10 |
| The architecture audit's "every instance in round 1" rule on a real diff | 8 |
| Two units that touch the same files, so one must wait | 6 then 7 (both edit the legal form) |
| Critical tier: `human-read`, the read packet, approval per head | 9, 10 |
| A critical unit with scenarios as well as your read | 10 |
| Medium diffs, near the 300-line review note | 4, 5, 7, 10 |

## Order

| Wave | Units | How | Why |
|---|---|---|---|
| A. Pilot | 1, then 2 | one at a time | Proves the route on Ramble before anything runs in parallel. Unit 1 has no scenarios and no page; unit 2 adds scenarios and a stack |
| B. Standard, in parallel | 3, 4, 5, 6, 8 | up to five builders; QA one at a time | Disjoint files. All auto-merge with no read |
| C. Dependent and critical | 7 (after 6 merges), 9, 10 | 7 alone; 9 and 10 together | 9 and 10 reach you as one packet, once every other check on both is green |

Stop rule: if wave A needs more than one fix to the pipeline itself, fix it and rerun the pilot before starting wave B.

## Estimate

In review rounds, as `plan-project` prices agent-built work. `round_days` is not set until wave A measures it, so there is no date range yet.

| FW | Rounds (o / m / p) | Your minutes |
|---|---|---|
| 1, 3, 6, 8 | 1 / 2 / 3 | 0 each |
| 2 | 1 / 2 / 3 | 0 |
| 4, 5, 7 | 2 / 2 / 3 | 0 each |
| 9 | 1 / 2 / 3 | 10 (read) |
| 10 | 2 / 3 / 3 | 20 (read, and try it on a stack) |

Your time outside the units: the setup steps below, then one sitting for the packet. At the last run's cost per unit the ten would come to about $180; treat that as a guess until the ledger has lines.

## Setup before the first unit

Ramble does not run `/senior --loop` today. It runs its own `ramble-pm` agent and merge desk. These steps connect the two. Each is marked with who does it.

| # | Step | Who | Notes |
|---|---|---|---|
| S1 | Decide the `integration` ruleset and branch | Dave | The drift check exits 1 until this is settled |
| S2 | Add the Ramble card, `ramble/.claude/pm.md` | Dave applies; draft is `card.md.draft` beside this file | `.claude/` is a protected path |
| S3 | One wrapper, `ramble-pm/tools/loop-publish.sh`: pushes the branch, posts the four agent verdicts as check runs, opens the PR, queues auto-merge and, for a critical unit, requests your review, all through the merge desk as the App | Written and dry-run tested (2026-12-25). Dave adds one allow rule for it | It refuses a unit with a missing or negative verdict, uncommitted changes, or a title with no unit id |
| S4 | A `qa-target:` card line in the loop, so QA tests a stack loaded with the unit's commit, not a dev server | Drafted in `vig/docs/upgrades/2026-12-factory/007/`; Dave applies | Ramble's dev server needs Postgres, so parallel units would share one database. A stack gives each run its own. One stack (`s3`) means QA runs one unit at a time |
| S5 | A browser for QA in Ramble sessions | Dave | Ramble's `.mcp.json` has only Neon. Without Playwright, QA reports BLOCKED on every unit with a page |
| S6 | Ten tickets and their scenario files | Claude writes; Dave files the issues, or says the PM may | Tickets in `tickets/`, scenarios in `ramble-pm/scenarios/`, written before any branch is cut |
| S7 | Commit `vig` and this folder | Dave | So the wave starts from a known state |

## Decisions for Dave

1. **The ten.** Accept the list, or swap any for an alternate. Units 6 and 10 are product choices the audit left open, so they are the most likely swaps.
2. **Which PM runs the wave.** The global `pm` with the new card, or Ramble's own `ramble-pm` agent taught to call `/senior --loop`. Recommended: the global `pm`, for this wave only, because every change in the upgrade sheet lives in it. This brings forward the RFC's "Ramble moves last".
3. **Approval window.** Leave it off, so standard units merge on the checks alone. That is the factory test. The review desk in `ramble-orb-stack` then stays advisory for standard units.
4. **Stacks now or later (S4).** Recommended: now. Without it, wave B cannot run QA in parallel safely.

## What this wave will not show

- Ten small units say little about large or design-led work.
- One wave cannot separate the effect of each change; the ledger gives totals, and the round counts point at change 002.
- Held-out scenarios hide by not sending. A builder that searched the disk could read `ramble-pm/scenarios/`.
- The scenarios are written by `tech-pm`, a model. Their quality is itself under test, so read the first two sets before wave B.
