# EW-METH-05 — Close the remaining modbus-sim frictions

Status: accepted 2026-12-10 — done; ready to integrate
Risk: MEDIUM (adapter templates, pitch and runbook templates, README)
Base commit: `81fbfca` (main)

The last four frictions from the first project built under E-W
(`docs/evidence/modbus-sim/ew-frictions.md`: F1, F2, F5, F7). Two were
mostly solved by EW-METH-03 and EW-METH-04 and need only their loose ends
tied; two are still open.

## Problem

- **F1 — the fault-code prefix has no stated source.** Since EW-METH-03
  the first pitch sets the conventions, prefix included
  (`templates/PITCH.md.template`, Bridge to E-W). But the runbook template
  still says only that the prefix "is declared in `AGENTS.md`"
  (`templates/RUNBOOK.md.template`, Fault table), without saying where it
  comes from.
- **F5 — the start of a project is not described.** Since EW-METH-04 the
  normal flow is commit the code, run VERIFY, commit the records, and the
  evidence stays current. The README's "Starting a new project" mentions
  neither that flow nor the pitch: it still says the agent reads "the
  contract, the spec if any, git history, and any handoff". A loose end
  of EW-METH-03: the README does not reflect what exists (Definition of
  Done, item 5).
- **F2 — two copies of the same instructions.** `AGENTS.md` and
  `CLAUDE.md` share almost all their text: of 52 and 58 lines, only the
  title, one sentence and Claude's paragraph on Codex and gstack differ.
  Every rule change is made twice; recording `E-SIM` in `modbus-sim` was.
- **F7 — an agent-drafted pitch can carry agent conventions.** In
  `SIM-01`, patterns and naming came from the agent's implementation
  choices, not the author's decisions. The author's acceptance is the
  only guard, and nothing in the template shows what is being ratified.
  Marking each item *(author)* or *(agent)* is what made it visible.

## Appetite

One working session.

## Solution

1. **F1:** the runbook template says the prefix is set by the project's
   first pitch and recorded in `AGENTS.md`.
2. **F5:** the README's "Starting a new project" describes the start as
   it is now: shape the first deliverable as a pitch in `docs/pitches/`;
   the agent reads the contract and the pitch first; finish with commit,
   VERIFY, and a commit of the records.
3. **F2:** `CLAUDE.md` stops copying. The template keeps E-W's managed
   marker, imports the shared rules with Claude Code's `@AGENTS.md`
   syntax, and keeps only what is Claude-specific (the paragraph on Codex
   and gstack). `AGENTS.md` stays the single copy of the rules, for
   every agent. Applied to this repository too.
4. **F7:** in the pitch template, "Conventions this pitch sets" asks to
   mark each item *(author)* or *(agent)* when an agent drafts the
   pitch, so the author sees what the acceptance ratifies.

## Rabbit holes

- **Agents that cannot import.** Only Claude Code reads `CLAUDE.md`, and
  it supports `@path` imports. Codex and the generic fallback read
  `AGENTS.md` directly. If the import turns out not to load in practice,
  item 3 is dropped and `CLAUDE.md` stays a full copy: nothing else
  depends on it.
- **Validating the origin marks.** Text only; no script checks them
  (EW-METH-03 no-go).
- **Rewriting the README.** Only "Starting a new project" changes.

## No-gos

- No upgrade of already-initialized projects (`plataforma-eventos`,
  `modbus-sim`).
- No change to `init-project.sh` logic: it renders the templates as
  today, and the managed-marker check is unchanged.
- No new contract key or subcommand.

## Bridge to E-W

- **Risk:** MEDIUM (templates that every new project receives).
- **Done means:**
  - `./tests/run.sh` green, with `test_init_project.sh` asserting that
    the rendered `CLAUDE.md` keeps the managed marker and imports
    `@AGENTS.md`; CI green on Ubuntu and macOS;
  - in this repository, after the change, a new Claude Code session
    started here shows the `AGENTS.md` rules as loaded (checked with
    `/memory`). The author's check, since it needs a fresh session.
- **Conventions this pitch sets:** none.

## Decision

- 2026-12-10, Álvaro: accepted as written.
- 2026-12-10, Álvaro: author's check passed. In a new Claude Code session
  in this repository, `/memory` listed `./CLAUDE.md` with `AGENTS.md`
  marked "@-imported": the rules load through the import, so item 3
  (F2) stays.
- 2026-12-10, Álvaro: integrated without the macOS CI job. GitHub could
  not acquire a macOS arm64 runner: run 48575325989 was cancelled three
  times with "The job was not acquired by Runner of type hosted" and
  never executed; Ubuntu (bash 5.2) passed. bash 3.2 is covered by
  VERIFY on the author's Mac (`/bin/bash` 3.2.57), PASS on a clean tree,
  recorded in `.engineering-workflow/VERIFY.json`. Follow-up: a separate
  pitch to make the macOS job reliable.
