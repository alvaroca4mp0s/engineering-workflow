# EW-METH-01 — Make EW's purposes explicit: deslop, evidence, operable without an agent

Status: approved — implemented on `feat/ew-meth-01`
Risk: MEDIUM (methodology text plus one template; per `RISK-MODEL.md` docs are LOW, the `init-project.sh` change makes it MEDIUM)
Base commit: 24d395c

## Goal

EW has always aimed at the same thing: an agent-agnostic methodology that keeps developed code operable over time. This change does **not** redefine EW. It writes its purposes down and closes the gaps that keep it from meeting them, taking what is worth keeping from EGM (google/elephant-goldfish-model, as adapted in `plataforma-eventos/docs/guia-egm.md`) and gstack.

| # | Purpose | Control question |
|---|---|---|
| P1 | Consistency | Does this code look like the rest of the repository? |
| P2 | No hallucination | Is every claim backed by evidence? |
| P3 | Simplicity | Is this the simplest solution that works? |
| P4 | Own voice | Does it follow the author's conventions, not the agent's? |
| P5 | Operable without an agent | Can a person with no LLM operate, diagnose, and repair it from the docs alone? |

P5 carries the car-diagnostics analogy: the system exposes **sensors** (commands with a normal range) and **stable fault codes** that narrow down where the damage is.

Rule: a mechanism that serves none of P1–P5 does not go in, whether it comes from EGM or gstack.

## Out of scope

- Migrating `plataforma-eventos` from EGM to EW → EW-METH-02.
- Spanish-language explainer and outreach documents for the method → EW-METH-03. The methodology itself stays in English: the field's vocabulary (AI slop, commit, push, review) is English, and translating it would strip context.
- New subcommands or changes to the `workflow.config.json` contract.
- Numeric code-size limits. "200 lines, not 22,000" illustrates a simplicity principle; it is not a metric.
- Making OpenSpec, gstack, or Codex mandatory.
- Rewriting the vault manual. Once this closes, the in-repo handbook is canonical.

## Verified state

Facts at `24d395c`:

- `methodology/` was unchanged since v0.1.0 (`git diff --stat 8931ead 24d395c -- methodology/` empty).
- **G1:** HIGH's independent review (`RISK-MODEL.md`, table) did not forbid handing the reviewer the implementer's conversation.
- **G2:** the DoD (`OVERVIEW.md`, item 2) required self-review for LOW, while the `RISK-MODEL.md` table required only `verify`; MEDIUM's "review" was unspecified.
- **G3:** `VERIFY.json` backs "tested", but closing did not distinguish "manually verified" or "deployed".
- **G4:** EW had no durable place for designs; EW-GOV-01B's brief lived in `HANDOFF.md` (commit `53c0a0c`), disposable per principle 7.
- **G5:** P3–P5 appeared nowhere as review criteria. The only fault-table precedent was `docs/TROUBLESHOOTING.md`, for EW itself.
- Principle 5 already reserves `AGENTS.md` for project-specific instructions → conventions go there, no new file.
- `init-project.sh` already copies files without overwriting (vendored methodology block) → pattern reused.

## Design

- **D1. Review by risk (G1, G2)** — `RISK-MODEL.md`, `OVERVIEW.md`. LOW: `verify`. MEDIUM: `verify` + self-review against the deslop checklist. HIGH: `verify` + independent review in a **fresh context** (reviewer gets the design doc and the commit, never the implementer's conversation) + design doc. CRITICAL: HIGH + adversarial review + durable human approval. The DoD now says exactly what the table says. No fresh-context reviewer available → record "independent review pending"; do not close as HIGH.
- **D2. Durable designs (G4)** — `OVERVIEW.md`. HIGH/CRITICAL designs live in `docs/designs/<ID>.md`: Goal and out of scope · Verified state · Design · Criteria and tests · Review · Approval · Result. This document is the example. `HANDOFF.md` may point to one, never hold one.
- **D3. Deslop checklist (P1–P5, G5)** — `RISK-MODEL.md`. Six questions on every review from MEDIUM up: no redundancy (search first), no overengineering, no noise, follows the repo's patterns, no silent errors, every claim has evidence. Findings go through the existing ACCEPT / REJECT / HUMAN DECISION rules.
- **D4. Operable without an agent (P5)** — `templates/RUNBOOK.md.template`, the only new template. `init-project.sh` copies it to `RUNBOOK.md` if absent, never overwrites. Sections: Operate · Sensors · Fault table · Recover. Fault codes are emitted literally by the code. DoD item 7: a change that adds a possible failure or alters operation updates the runbook. Deslop item 5 enforces it.
- **D5. Evidence states at close (G3)** — `OVERVIEW.md`. Implemented · Tested · Manually verified · Deployed · Pending. Text only.
- **D6. Adapters and own voice** — both adapter templates get a "Project conventions" section, filled in by the author, and the new gates. The Claude adapter adds: gstack and Codex are optional tools inside the gates; a review in the same session is self-review whatever tool runs it.

## Criteria and tests

| Scenario | Expected | Level |
|---|---|---|
| `init-project.sh` on a new project | Creates `RUNBOOK.md` identical to the template | test (`test_init_project.sh`) |
| Re-init with an existing `RUNBOOK.md` | Left untouched | test (`test_init_project.sh`) |
| Existing suite | Still green | `engineering-workflow verify .` → PASS, clean tree |
| Risk table and DoD agree on all 4 levels | No contradiction | self-review (D3) |

## Decisions

- 2026-12-08, Álvaro: approved the trimmed design (MEDIUM, no numeric budget, deslop checklist, RUNBOOK as the only new template).
- Language: English for the methodology, templates, and this design doc. Spanish outreach → EW-METH-03.
- Fault codes: `E-<AREA>-<NNN>` is only a suggestion in the template; each project declares its prefix in `AGENTS.md`.

## Review

Self-review against the deslop checklist (MEDIUM):

1. Redundancy — reuses init's copy-once pattern; the vendored methodology and root `AGENTS.md`/`CLAUDE.md` are re-rendered copies (EW self-hosts), not new logic. PASS.
2. Overengineering — no new subcommand, contract key, or file beyond the RUNBOOK template. PASS.
3. Noise — PASS.
4. Patterns — follows init's `ew_log_info "… left untouched"` style. PASS.
5. Silent errors — **finding, ACCEPTED**: the new `cp` of the RUNBOOK ignored failure and would log "created" anyway; fixed with `|| exit 1` (the script has no `set -e`). The same pre-existing pattern in the vendored-methodology `cp` is out of scope → recorded as pending.
6. Evidence — `tests/run.sh` 11/11 and `engineering-workflow verify .` in the commit.

Known limitation (REJECTED as a defect, documented in `docs/OPERATIONS.md`): deleting `RUNBOOK.md` in a non-operated project and re-running init recreates it.

## Result

See the commit that introduces this file for the change set and the VERIFY evidence.
