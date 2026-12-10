# EW-METH-03 — SHAPE produces a pitch

Status: accepted 2026-12-10 — implemented on `feat/ew-meth-03`
Risk: MEDIUM (methodology text, two adapter templates, one new template)
Base commit: `2f93214` (main)
Format: Shape Up pitch. It is also the first example of what this pitch
proposes.

## Problem

E-W names a SHAPE stage, but SHAPE produces nothing. `OVERVIEW.md`
(Lifecycle, SHAPE) only says "turn an ambiguous request into a bounded
proposal"; no artifact, no place. The only durable design document,
`docs/designs/<ID>.md`, is required from HIGH up (`OVERVIEW.md`, Design
docs), so ordinary work has no written definition at all.

What that cost on the first project built from scratch under E-W
(`modbus-sim`, 2026-12-10; friction F6 in
`docs/evidence/modbus-sim/ew-frictions.md`):

- The author's decisions were made in a chat and never written down:
  standard library only, read-only, registers ×100 as signed 16-bit,
  signals with a sine wave plus noise.
- The "Project conventions" in `AGENTS.md` were therefore asked for
  **after** the code existed, as a separate chore, with no source to
  derive them from. Four of the five are still blank in `modbus-sim`,
  and all five in E-W itself.
- The RUNBOOK's fault-code prefix waited on those conventions (F1).

The author already defines deliverables with Shape Up pitches. E-W should
use that, not invent another format.

## Appetite

Small batch: one working session. If it does not fit, cut scope (see
No-gos), do not extend the time.

## Solution

1. **A pitch template**, `templates/PITCH.md.template`, with the five
   Shape Up sections: Problem · Appetite · Solution · Rabbit holes ·
   No-gos. It adds one closing block, **Bridge to E-W**, with three short
   fields: risk level; what "done" means (the evidence that closes it);
   the project conventions this pitch sets.
2. **Where pitches live:** `docs/pitches/<ID>.md` in each project.
   `init-project.sh` does not create one: the author writes the first
   pitch when defining the deliverable. It only mentions the template in
   its final message.
3. **When a pitch is needed:** one pitch per deliverable (a bet), not per
   commit. Changes inside an accepted pitch need no new pitch. LOW work
   needs none.
4. **SHAPE in `OVERVIEW.md`:** SHAPE ends with an accepted pitch. A HIGH
   or CRITICAL design doc then links its pitch instead of repeating
   problem and scope ("Goal and out of scope" becomes "Pitch: <link>,
   plus anything the design adds").
5. **Conventions come from the pitch.** The "Project conventions" text in
   both adapter templates changes from "filled in by the author" to
   "filled in by the author, derived from the accepted pitches (their
   no-gos and Bridge to E-W)". An agent may draft a pitch; the author's
   acceptance is what makes its conventions the author's own (P4).
6. **Reading order:** both adapter templates add `docs/pitches/` (the
   pitch for the current work) after the contract, so an agent reads
   what is expected before reading what changed.
7. **Acceptance test on a real project:** write the retroactive pitch of
   `modbus-sim` from the decisions already taken. If the four blank
   conventions do not fall out of it, the template is wrong.

## Rabbit holes

- **Validating pitches with a script** (required sections, status
  fields). That turns a thinking document into a form. Text only.
- **Shape Up's team ceremony:** betting table, six-week cycles, cooldown.
  This is a personal tool; the appetite field is enough.
- **Two documents saying the same thing.** The pitch says what and why;
  the design doc (HIGH) says how. Item 4 is the guard: the design links,
  it does not copy.
- **Upgrading already-initialized projects.** There is no upgrade path
  (`MAINTENANCE.md`). `modbus-sim` gets the change by hand as part of
  item 7; other projects are not touched.

## No-gos

- OpenSpec: untouched. The `spec_tool` contract field and the adapters'
  `openspec/` line stay as they are, dormant. Removing them changes
  contract v1 and is a separate decision.
- No new subcommand, contract key, or script logic beyond the final
  message of `init-project.sh`.
- No retroactive pitches for E-W's past work (BET 1, BET 2, EW-GOV-*,
  EW-METH-01/02).
- No Spanish outreach (the old EW-METH-03 scope, paused until E-W proves
  mature).

## Bridge to E-W

- **Risk:** MEDIUM. Verify plus self-review against the deslop checklist.
- **Done means:** the template exists; `OVERVIEW.md` and both adapter
  templates say what Solution 4–6 say; `./tests/run.sh` passes and CI is
  green on Ubuntu and macOS; the `modbus-sim` retroactive pitch exists
  and the author confirms its conventions.
- **Conventions this pitch sets for E-W itself** (they apply only if the
  author accepts the pitch):
  - Dependency policy: bash 3.2+, git and jq only; anything else is
    optional and detected, never required.
  - What we don't do: no lifecycle state machine; no validation of
    documents' content; no feature without a friction or finding that
    asks for it.

## Decision

- 2026-12-10, Álvaro: accepted as written, including the two conventions
  in Bridge to E-W.
- 2026-12-10, Álvaro: done criterion changed. The `modbus-sim`
  retroactive pitch (`SIM-01`) exists and its result is recorded as
  friction F7 (only part of the conventions came from the author's
  decisions); the author's confirmation of its conventions is dropped
  from "Done means". `SIM-01` stays pending in `modbus-sim`; a copy is
  kept in `docs/evidence/modbus-sim/`.
  Integrated to main with CI green on Ubuntu and macOS (run 48525896862).
