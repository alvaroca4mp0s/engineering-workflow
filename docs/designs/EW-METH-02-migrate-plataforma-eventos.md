# EW-METH-02 — Migrate plataforma-eventos from EGM to EW

Status: implemented — plataforma-eventos `chore/adopta-ew` (`3782687`, evidence `caf7555`), not pushed
Risk: MEDIUM (process docs and agent instructions of a production project; no application code)
Base commits: EW `0a6716d` · plataforma-eventos `75452a9` (branch `docs/migracion-produccion`)

## Goal

`plataforma-eventos` (NexoRonda) runs a manual adaptation of EGM
(`docs/guia-egm.md`). EW-METH-01 absorbed what was worth keeping from EGM
into EW, so the project can now follow EW itself: one methodology across
the user's projects, with EW's deterministic gates (`VERIFY.json`,
`APPROVALS.log`) instead of prose-only ones. This is the first real
adoption of EW outside its own repo, so it also tests `init-project.sh`
against an existing, non-EW `AGENTS.md`.

## Out of scope

- Rewriting historical designs, reviews and QA reports that mention EGM
  (about 10 files under `docs/`). They describe what was done under EGM;
  they stay as written.
- Changing `docs/traspaso-agente.md`, the project's own durable state
  document. EW's `HANDOFF.md` is a disposable session note and does not
  replace it.
- Filling `RUNBOOK.md` with real fault codes: the app does not emit stable
  codes yet. That is a later project task, not part of the migration.
- Installing EW globally (`install.sh`) or adding OpenSpec. Scripts run
  from the clone.
- The pre-existing unchecked `cp` in `init-project.sh` (separate finding).

## Verified state (plataforma-eventos at `75452a9`)

- No `.engineering-workflow/`, no `CLAUDE.md`. `AGENTS.md` exists (83
  lines, Spanish, no EW marker) and opens with an EGM block.
- `docs/guia-egm.md` (123 lines): roles Elephant/Goldfish/Álvaro, a 5-step
  cycle, levels Trivial/Normal/Sensible with a gstack table (added in
  `bec25b9`, only on this branch), a design template, and a "close without
  overstating evidence" table.
- `docs/designs/` already holds `<change>.md`, `-revision.md`,
  `-resoluciones.md` triples — the same layout EW asks for.
- `package.json` scripts: `lint`, `typecheck`, `test` (Vitest), `build`.
  CI (`.github/workflows`) runs the same plus E2E against Postgres.
- `docs/migracion-produccion` is 4 commits ahead of `main`, 0 behind.

## Mapping EGM → EW

| EGM (guia-egm.md) | EW |
|---|---|
| Trivial (errata, text, style) | LOW — `verify` |
| Normal (bounded feature, no permissions or sensitive data) | MEDIUM — `verify` + self-review with the deslop checklist |
| Sensible (permissions, auth, data, concurrency, publication) | HIGH — design doc + independent review in a fresh context |
| Production deploy, production data, migrations on prod | CRITICAL — HIGH gates + approval recorded in `APPROVALS.log` |
| Elephant | implementing agent |
| Goldfish | independent reviewer in a fresh context |
| "revisión independiente pendiente" | "independent review pending" (same rule, `RISK-MODEL.md`) |
| Close table (implemented / tested / manually verified / deployed / pending) | kept verbatim — it is the project form of deslop item 6 |

EGM put production deploy under "explicit authorization". EW makes it
CRITICAL, which adds a durable record. That is the only gate that gets
stricter.

## Design

On a new branch `chore/adopta-ew` from `docs/migracion-produccion`:

1. Run `scripts/init-project.sh` from the EW clone. Expected: creates
   `.engineering-workflow/` (contract, vendored methodology, HANDOFF),
   `CLAUDE.md`, `RUNBOOK.md`; `AGENTS.md` conflicts (exit 2) and gets a
   proposal + backup.
2. Contract: `commands.verify = npm run lint && npm run typecheck && npm test`,
   `test = npm test`, `build = npm run build`, default risk MEDIUM.
3. `AGENTS.md`: EW managed block (template text, English, untouched so
   future upgrades diff cleanly) + "Project conventions" holding the
   author's existing *Convenciones* bullets moved verbatim (the template
   reserves that section for the author: fields with no existing bullet stay
   blank, no agent-written conventions) + the existing Spanish content, with the
   EGM block replaced by a pointer to `docs/guia-ew.md`.
4. `CLAUDE.md`: template, plus one line sending Claude Code to `AGENTS.md`
   for the project rules (until now Claude Code had no project file).
5. `docs/guia-ew.md` (Spanish): the mapping above, roles, the gstack table
   with EW levels, the design template and the close table carried over.
   `docs/guia-egm.md` gets a "reemplazada por `docs/guia-ew.md`" notice at
   the top; its body stays as history.
6. `RUNBOOK.md`: keep the template, point *Operate/Recover* at
   `docs/despliegue.md`; fault table left empty on purpose.
7. Run VERIFY through `scripts/verify-project.sh` and record the result.

Rollback: delete the branch. Nothing outside the repo changes.

## Acceptance

- `init-project.sh` exits 2 only for `AGENTS.md`; after the manual merge
  it reports `AGENTS.md already managed`.
- `verify-project.sh` exits 0 and writes `VERIFY.json` with the branch HEAD.
- No file under `src/`, `prisma/`, `e2e/` or `deploy/` changes
  (`git diff --stat` on those paths is empty).
- Every rule of `guia-egm.md` §1–§5 maps to a line in `guia-ew.md` or
  `RISK-MODEL.md`, or is listed as dropped with a reason.

## Decisions (Álvaro, 2026-12-09)

- Base branch: `docs/migracion-produccion`.
- `guia-egm.md` is archived with a notice, not deleted; historical
  documents are not rewritten.

## Result

plataforma-eventos, branch `chore/adopta-ew` from `75452a9`:
`3782687` (adoption) + `caf7555` (VERIFY record and handoff).

- `init-project.sh`: first run exit 2, only `AGENTS.md` in conflict
  (proposal + backup); after the merge, a second run reports
  `created=0 skipped(already-managed)=2 conflicts=0`.
- `verify-project.sh` on `3782687`, clean tree: PASS, exit 0 — lint,
  typecheck, Vitest 155 passed / 30 skipped (the same counts
  `docs/traspaso-agente.md` reports). E2E not run: no application code
  changed.
- `git status --short -- src prisma e2e deploy`: empty.
- Mapping of `guia-egm.md`: §1 roles → guía §2; §2 cycle → §3; levels and
  gstack → §1 and §4; §3 template → §5 (adds a `Riesgo:` line); §4
  copyable prompts → §7, its permissions example stays in `guia-egm.md` §4
  (referenced); §5 close table → §6 (adds `VERIFY.json`). Dropped with
  reason: "no instalar plugins … como parte de esta adopción documental"
  (scoped to the EGM adoption, which is over) and "no habilita `/egm-*`"
  (EGM-specific).
- `RUNBOOK.md` → `docs/despliegue.md` (backups at §Backups, rollback at
  line 115).

Self-review (deslop): no ACCEPT findings. One HUMAN DECISION: `guia-egm.md`
banned gstack `/ship` "mientras no haya remote"; the repo now has a GitLab
remote. The ban is kept, its reason relabelled "regla heredada"; Álvaro
decides whether it stays.

Observed on EW itself: `init-project.sh` handled a real foreign
`AGENTS.md` as designed. The merge of proposal + existing file is manual
and was done with a one-off script; no tooling gap worth a change yet.
