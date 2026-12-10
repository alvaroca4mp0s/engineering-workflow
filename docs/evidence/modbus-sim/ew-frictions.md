# E-W frictions observed while building modbus-sim

First project written from scratch under engineering-workflow v0.1.0
(2026-12-10). Each entry names the E-W purpose (P1–P5, `OVERVIEW.md`) it
touches and the evidence. This feeds E-W's maturity; it is not a task list
for this project.

| # | Friction | Purpose | Evidence | Weight |
|---|---|---|---|---|
| F1 | The RUNBOOK template says the fault-code prefix "is declared in `AGENTS.md`", but `AGENTS.md` "Project conventions" may only be filled by the author. An agent writing the first fault code must either stop and wait, or pick a prefix provisionally. `E-SIM` was picked provisionally; the author confirmed it the same day. | P4 vs P5 | `RUNBOOK.md` template, Fault table; `AGENTS.md`, Project conventions | Medium: blocks the first coded error in every new project |
| F2 | `init-project.sh` creates `AGENTS.md` and `CLAUDE.md`, ~85% identical (16 of 49 lines differ). In a small project that is two copies of the same instructions to keep in sync. | P3 | `diff AGENTS.md CLAUDE.md`; recording the fault-code prefix meant the same edit in both files | Low |
| F3 | The default ignore template still tracks `VERIFY.json` and `HANDOFF.md`, so committing them leaves them one commit stale, as E-W documented for itself. Here the "local snapshots" pattern was applied by hand. | P2 | `.engineering-workflow/.gitignore`; E-W `docs/OPERATIONS.md` | Medium: every adopter hits it |
| F4 | `RISK-MODEL.md` examples are web/app oriented (schema, auth, production data). For industrial code there is no hint that a Modbus **write** client (acts on the field) is far riskier than this read-only simulator. The project had to judge that alone (MEDIUM here). | P2 | `RISK-MODEL.md` table | Medium for industrial projects |
| F5 | VERIFY needs a commit first (it records HEAD), so the first commit cannot carry its own evidence. Expected, but not stated in the quick start. | P2 | `verify-project.sh` records `no-commits` before the first commit | Low |
| F6 | SHAPE produces no document. The author's decisions (standard library only, read-only, register encoding) were made in conversation and never written down, so the `AGENTS.md` conventions were asked for at the end instead of being derived from the initial definition. Author's decision (2026-12-10): SHAPE should produce a Shape Up pitch; OpenSpec is not wanted for now. | P4, P2 | `OVERVIEW.md` SHAPE (description only); no pitch in this repo | High: conventions and scope lack a source |
| F7 | Acceptance test of EW-METH-03 (retroactive pitch `docs/pitches/SIM-01-modbus-simulator.md`): of the four blank conventions, only dependency policy and part of "what we don't do" came from the author's decisions. Patterns and naming came from the agent's implementation choices; they become the author's only if the author confirms the pitch. The shaping questions asked before coding did not cover structure or naming. | P4 | `SIM-01`, each item marked *(author)* or *(agent)* | Medium: a pitch drafted by an agent can carry agent conventions in; the author's confirmation is the only guard |

What helped:

- The deslop checklist caught a real defect before the first commit: an
  abrupt client disconnect produced a bare traceback with no fault code
  (item 5, "no silent errors"). Fixed, with a test.
- Writing the RUNBOOK sensors first made the bundled reader
  (`python3 -m modbus_sim.read`) an obvious requirement, not an extra.
