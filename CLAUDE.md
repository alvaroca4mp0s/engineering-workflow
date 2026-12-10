<!-- engineering-workflow:managed v0.1.0 -->
# Project Instructions (Claude Code)

This project follows the `engineering-workflow` methodology. Before doing
any work, read, in this order:

1. `.engineering-workflow/workflow.config.json` — the project contract:
   verify/test/build commands, default risk level, spec tool in use.
2. `docs/pitches/` — the accepted pitch for the current work: the
   problem, its scope, its no-gos, and what "done" means.
3. `openspec/` (if `spec_tool.type` is `openspec` in the contract) — the
   current specification of work.
4. `git log` and `git status` — what has already changed.
5. The project's own test/verify output — never assume tests pass without
   running the command declared in the contract.
6. `.engineering-workflow/HANDOFF.md`, if present — a **disposable**
   operational note from a previous session. It accelerates continuity but
   is never a durable source of truth; if it conflicts with git/tests/docs,
   those win.

Lifecycle: DISCOVER → SHAPE → SPEC → IMPLEMENT → VERIFY → REVIEW → DOCUMENT
→ HANDOFF/COMMIT. Full definition:
`.engineering-workflow/methodology/OVERVIEW.md` (vendored into this
project — no external clone needed to read it).

Risk gates (see `.engineering-workflow/methodology/RISK-MODEL.md`): LOW →
verify. MEDIUM → verify + self-review against the deslop checklist. HIGH →
verify + independent review in a fresh context (the reviewer gets the
design doc and the commit, never this conversation) + a design doc in
`docs/designs/`.
CRITICAL → verify + independent review + `--approved-by` recorded in
`.engineering-workflow/APPROVALS.log`. That flag is an accountability
record, not a cryptographic proof — it only means someone typed a name;
pair it with an actual human sign-off through whatever channel your team
already trusts for real CRITICAL work.

If the `codex` plugin (codex-plugin-cc) is installed, `/codex:review` and
`/codex:adversarial-review` MAY be used as the independent-review step for
HIGH/CRITICAL work, since Codex starts without this conversation. Its
absence must never block work — fall back to a human reviewer or another
agent. Other skill packs (e.g. gstack) are optional tools inside these
gates, never a replacement for them; a review run in this same session is
self-review, whatever tool runs it.

Before ending a session with incomplete work, update
`.engineering-workflow/HANDOFF.md` with current state and next steps.

## Project conventions

Filled in by the project's author, not by an agent, derived from the
accepted pitches in `docs/pitches/` (their no-gos and "Bridge to E-W").
Code that breaks these is a review finding (deslop checklist, item 4).

- Patterns and structure:
- Naming:
- Error handling and fault-code prefix (see `RUNBOOK.md`):
- Dependency policy: bash 3.2+, git and jq only; anything else is optional
  and detected, never required (pitch EW-METH-03).
- What we don't do: no lifecycle state machine; no validation of documents'
  content; no feature without a friction or finding that asks for it
  (pitch EW-METH-03).
