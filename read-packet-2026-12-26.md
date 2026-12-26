# Read packet, 2026-12-26

Every unit below has passed every other check. Fill in Decision: `approve`, or `send back: <reason>`.
An approval is for the head shown. Nothing pushes to a unit in this packet unless it conflicts with its base.

| Unit | Tier | Head | Look at | Scenarios | Where to try it | Decision |
|---|---|---|---|---|---|---|
| **1080**: U-067: A person with roles on several hosts can choose which host's dashboard they see (#1080), round 1 | critical | `73214858e4` | [PR 1089](https://github.com/defaultdave/ramble/pull/1089/files): `src/lib/hostAccess.ts` (grant match), `src/server/hostDashboard.ts` (only place the choice is passed in), `src/server/db/hostDashboard.ts` (host names) | 7 of 7 | `~/Workspace/ramble-orb-stack/stack s3 load unit/U-067-1080`, then invite owner.a@ramble.test as staff of Kiln & Clay |  |
| **1079**: U-070: Host cancel checks the impact fingerprint inside the session lock (#1079), round 0 | critical | `7d69e49edd` | [PR 1088](https://github.com/defaultdave/ramble/pull/1088/files): `src/server/db/cancelSession.ts` (where the check sits), `src/server/db/hostCancelSession.ts` (already-cancelled uses the locked row) | none (a race; db test) | nothing visible changes |  |

## Left out

- 1076: step is implement, not done
