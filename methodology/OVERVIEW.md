# Methodology Overview

This document defines the core development lifecycle. It is intentionally
agnostic: it does not name any specific coding agent, model, or vendor.
Anything that reads this file — human or agent — should be able to follow
it without any other context.

## Purpose

The methodology exists so that code stays operable over time, whoever —
or whatever — wrote it. Every rule below serves at least one of these
purposes; a rule that serves none does not belong here.

| # | Purpose | Control question |
|---|---|---|
| P1 | Consistency | Does this code look like the rest of the repository? |
| P2 | No hallucination | Is every claim backed by evidence? |
| P3 | Simplicity | Is this the simplest solution that works? |
| P4 | Own voice | Does it follow the author's conventions, not the agent's? |
| P5 | Operable without an agent | Can a person with no LLM operate, diagnose, and repair it using only the repository's documentation? |

P5 works like a car's diagnostics: the system exposes **sensors**
(commands with a known normal range) and emits **stable fault codes**, so
whoever is at the wheel can narrow down the damaged area before opening
anything. See `RUNBOOK.md` below.

## Lifecycle

```
DISCOVER → SHAPE → SPEC → IMPLEMENT → VERIFY → REVIEW → DOCUMENT → HANDOFF / COMMIT
```

- **DISCOVER** — understand the current state of the system and the problem
  before proposing changes. Read code, tests, docs, and prior decisions.
- **SHAPE** — turn an ambiguous request into a bounded proposal: a pitch
  (see Pitches below) that states the problem, the appetite, what is in
  and out of scope, and the trade-offs. SHAPE ends when the author
  accepts it.
- **SPEC** — write down what will change and why, in a form durable enough
  to survive a context reset. A spec tool (e.g. OpenSpec) MAY be used here;
  it is never required.
- **IMPLEMENT** — make the change.
- **VERIFY** — run the project's own deterministic checks (build, lint,
  tests). An agent's own claim of correctness is never a substitute for
  running these checks and inspecting their exit codes.
- **REVIEW** — assess the change at a depth proportional to its risk (see
  `RISK-MODEL.md`). Review may be self-review, another agent, or a human.
- **DOCUMENT** — update durable documentation: README, ADRs, operational
  docs. Only decisions and behavior that outlive this change belong here.
- **HANDOFF / COMMIT** — persist the change (git) and, if the work is
  incomplete, leave a temporary operational note (`HANDOFF.md`) describing
  state and next steps for whoever continues — the same agent in a future
  session, or a different one entirely.

## Principles

1. Durable state lives in the repository, not in an agent's memory.
2. A spec tool (e.g. OpenSpec) MAY represent the specification of work. It
   is optional and never assumed to be present.
3. Git represents change history. It is the source of truth for "what
   changed."
4. Tests and deterministic checks represent verification. Nothing else
   does.
5. `AGENTS.md` represents project-specific instructions for agents.
6. Skills represent reusable procedures. They operationalize this document
   for a specific agent; they do not redefine it.
7. `HANDOFF.md` is a temporary, disposable operational artifact. It
   accelerates continuity across sessions/agents but is never treated as a
   durable source of truth — durable decisions belong in ADRs and docs,
   durable approvals belong in an approvals record, not in `HANDOFF.md`.
   Like `VERIFY.json`, it is a snapshot of one HEAD; it can be committed
   and travel between machines, and committing it does not make it stale
   (see `docs/OPERATIONS.md`, "Committing snapshots").
8. ADRs and documentation preserve durable decisions and their reasoning.
9. Any agent must be able to replace another without manually
   reconstructing context by hand — by reading the pitch, the spec (if
   any), git history, tests, docs, and handoff, in that order.
10. The methodology is independent of programming language and framework.
11. The concrete commands for verify/test/build belong to the project, and
    are declared in that project's `workflow.config.json` — never hardcoded
    into this tooling.
12. An LLM stating "PASS" is never equivalent to verification. Verification
    means running the project's declared deterministic command and
    inspecting its exit code and output.
13. Destructive or privileged operations require explicit, gated approval.
    See `RISK-MODEL.md`.
14. The depth of review must be proportional to risk. Not every change
    needs the same scrutiny.

## Pitches

Each deliverable (a bet, not a commit) starts from a Shape Up pitch in
`docs/pitches/<ID>.md`, with these sections: Problem · Appetite ·
Solution · Rabbit holes · No-gos · Bridge to E-W (risk level; what "done"
means, as evidence; the project conventions this pitch sets) · Decision.
Template: `templates/PITCH.md.template` in the engineering-workflow clone.
Changes inside an accepted pitch need no new pitch; LOW work needs none.

An agent may draft a pitch; the author's acceptance makes its decisions
the author's own. That is where the "Project conventions" in `AGENTS.md`
come from: they are derived from accepted pitches, not asked for after
the code exists.

## Design docs

HIGH and CRITICAL work adds a design doc in `docs/designs/<ID>.md` with
these sections: Pitch (a link, plus any scope the design adds) · Verified
state (facts with `file:line` or a command, kept apart from hypotheses) ·
Design · Criteria and tests · Review · Approval · Result. The pitch says
what and why; the design says how, and never copies the pitch. MEDIUM
work needs no design doc. `HANDOFF.md` may
point to a pitch or a design doc but never holds one: it is disposable,
they are not.

## RUNBOOK.md

Every project that is deployed or operated keeps a `RUNBOOK.md` at its
root, written for a person with no agent available: how to operate it,
its sensors, its fault table, and how to recover. `init-project.sh`
creates it from a template; delete it if the project is never operated.
The project's code emits the fault codes literally in logs and errors, so
grepping a code leads straight to its row in the table.

## Optional capabilities

The following are capabilities the methodology can use *if present*, and
must never require:

- A spec tool such as OpenSpec.
- Any specific coding agent (Claude Code, Codex, or others).
- Any agent plugin or extension (e.g. a review/transfer plugin).

## Definition of Done

A unit of work is done when, and only when:

1. **VERIFY passed with real evidence.** The project's declared `verify`
   command was actually run and exited `0`. Not asserted, not remembered
   from an earlier turn — run again, now, against the current state.
2. **REVIEW happened at the depth the risk level demands** (see
   `RISK-MODEL.md`) — none beyond VERIFY for LOW, self-review against the
   deslop checklist for MEDIUM, fresh-context independent review for
   HIGH, the same plus adversarial review and durable human approval for
   CRITICAL.
3. **Every finding from that review is resolved**, not just noted: fixed
   and re-verified, or explicitly rejected with a documented rationale, or
   escalated to a human decision. An accepted finding left unresolved
   means the work is not done, regardless of how much else is finished.
4. **SPEC, if one was used for this work, matches what was actually
   built** — no spec left describing a design that was abandoned mid-way.
5. **Documentation reflects only what exists.** Anything a durable doc
   claims (a command, a path, a behavior) must be true of the code as it
   stands, checked, not assumed.
6. **State is persisted in the repository** — git history, and if the
   work is handed off incomplete, an updated `HANDOFF.md` — not left only
   in an agent's conversation memory.
7. **`RUNBOOK.md` still tells the truth.** If the project has one and the
   change adds a possible failure or alters how the system is operated,
   the runbook was updated in the same change.

The closing report keeps these states apart and never lets one stand in
for another:

| State | Evidence |
|---|---|
| Implemented | Commit and files changed |
| Tested | `VERIFY.json`: command, exit code, HEAD, clean tree |
| Manually verified | Who verified, and the exact path they walked through |
| Deployed | Version/image, migrations, and post-deploy checks |
| Pending | What was not run, not resolved, or is blocked |

A change that passes tests but has an unresolved accepted review finding
is not done. A change with perfect code but no verification evidence is
not done. "Looks right" is never a substitute for any of the above.

The core (this document, the risk model, the project contract, and the
deterministic scripts) must remain fully usable with none of the above
installed.
