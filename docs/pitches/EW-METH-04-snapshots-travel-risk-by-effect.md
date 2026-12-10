# EW-METH-04 — Snapshots that travel; risk by what the code can affect

Status: accepted 2026-12-10 — done; integrated to main
Risk: MEDIUM (shell logic in `common.sh`, methodology text, this repo's
ignore rules)
Base commit: `894c4cb` (main)

Two frictions from the first project built under E-W, in one pitch
because both are small and both came from the same test
(`docs/evidence/modbus-sim/ew-frictions.md`, F3 and F4).

## Problem

**F3 — a committed snapshot is reported stale.** `HANDOFF.md` and
`VERIFY.json` record the HEAD they were produced at. Committing them
creates a new commit, so the committed copy always names its parent and
`read-handoff.sh` warns that it is stale (`common.sh`,
`ew_warn_stale_handoff` and `ew_check_verify`, which compare commit ids
exactly). E-W answered by recommending local, untracked snapshots
(`docs/OPERATIONS.md`, "Local snapshots (recommended)") and applied that
to itself. But:

- the author works on a Mac and on Ubuntu Server and continues work from
  one machine on the other; git is how the handoff travels between them
  (`ENGINEERING-WORKFLOW-HANDBOOK.md:39`). Untracked snapshots do not
  travel;
- the default ignore template still tracks both files
  (`templates/EW-GITIGNORE.template`), so E-W recommends one pattern and
  installs the other.

**F4 — the risk model gives no hint for code that acts on the world.**
The examples in `RISK-MODEL.md` (table) are web/app ones: schema, auth,
production data. Nothing says that a client **writing** to a PLC is far
riskier than one reading it. Since EW-METH-03 each pitch states its risk
and why, and `SIM-01` got it right on its own ("a client that writes to
field devices would be HIGH or CRITICAL"), but every project has to
rediscover the criterion.

## Appetite

One working session.

## Solution

**F3: keep committing the snapshots; teach the checks what a snapshot
commit is.**

1. One helper in `common.sh`: a recorded commit still describes the
   current code when it is an ancestor of HEAD and every file changed
   since then is one of E-W's own records: `.engineering-workflow/`
   `HANDOFF.md`, `VERIFY.json`, `APPROVALS.log`.
2. `ew_warn_stale_handoff` and `ew_check_verify` use it instead of
   comparing commit ids exactly. Everything else in the checks stays:
   FAIL status, dirty tree, strict mode's current-tree check.
3. `docs/OPERATIONS.md`: transported snapshots become the default and
   need no workaround; local snapshots remain an option for single-machine
   work. `OVERVIEW.md` principle 7 drops "a committed copy always
   describes the commit before it".
4. This repository goes back to tracking both files (undoing the
   decision taken in `fix/ew-review-01`), so the handoff travels between
   the Mac and Ubuntu.

**F4: classify by what the change can affect, not by technology.**

5. `RISK-MODEL.md` table: HIGH adds "code that writes to external systems
   or devices"; CRITICAL adds "code that acts on physical processes or
   equipment in operation". One rule line: reading is lower risk than
   writing, and writing to a test system lower than to one in operation.
   It reads the same for a PLC write in a plant and for publishing to a
   live Shopify store (already CRITICAL as "production deployment").

## Rabbit holes

- **Allowing too much.** Only the three record files are exempt; any
  other change, even a comment, makes the snapshot stale. Not
  configurable.
- **Rewritten history.** A recorded commit that is not an ancestor of
  HEAD (rebase, other branch) is stale, as today.
- **`APPROVALS.log` in the exempt set.** A CRITICAL handoff appends to
  it, and committing approval and handoff together is the natural flow.
  An approval record does not change the code that was verified.
- **Domain tables.** No per-industry risk lists (mining, oil and gas,
  energy, e-commerce). One domain-neutral criterion; the detail belongs
  in each project's pitch.

## No-gos

- No change to the `VERIFY.json` schema or the contract.
- No change to the default ignore template: with this fix, tracking the
  snapshots is the right default.
- No upgrade of already-initialized projects (`plataforma-eventos`,
  `modbus-sim`); they pick it up when re-vendored by hand.
- No new subcommand.

## Bridge to E-W

- **Risk:** MEDIUM. It changes when evidence counts as current, which is
  a gate input, so the tests must cover both directions (accepted and
  refused).
- **Done means:**
  - tests: a commit touching only record files keeps HANDOFF and VERIFY
    current; a commit touching any other file makes them stale; a
    non-ancestor recorded commit is stale; `--require-verify` passes after
    committing `VERIFY.json`;
  - `./tests/run.sh` green and CI green on Ubuntu and macOS;
  - in this repository, `read-handoff.sh` shows no stale warning after
    committing the handoff, on the Mac and, after `git pull`, on Ubuntu.
    That last check is the author's.
- **Conventions this pitch sets:** none.

## Decision

- 2026-12-10, Álvaro: accepted as written, including `APPROVALS.log` in
  the exempt set and this repository tracking its snapshots again.
- 2026-12-10, Álvaro: author's check passed. After `git pull` on Ubuntu,
  `read-handoff.sh` printed nothing: the handoff and its evidence,
  committed on the Mac, were current there. The first attempt warned
  "VERIFY evidence invalid" because that machine had no jq; the file
  was byte-identical to the Mac's. Fixed in `8e90296` (the message now
  says jq is not installed). CI green on Ubuntu and macOS.
