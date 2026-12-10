# engineering-workflow

A portable, versioned, agent-agnostic development methodology:

```
DISCOVER → SHAPE → SPEC → IMPLEMENT → VERIFY → REVIEW → DOCUMENT → HANDOFF / COMMIT
```

It does not depend on any specific coding agent, model, or plugin. It works
with Claude Code, Codex, a plain human in a shell, or any future agent that
can read markdown and run shell commands. See `methodology/OVERVIEW.md` for
the full lifecycle and principles, and `methodology/RISK-MODEL.md` for the
risk-based review gates.

`engineering-workflow` provides a small operational framework for developing
software with AI coding agents without making the project dependent on the
memory, context, or lifecycle of any particular agent.

> Durable project state belongs in the repository, not in the agent
> conversation.

## Why

Working with coding agents surfaces a recurring set of problems this
methodology exists to answer:

- An agent hits its context or session limit mid-task — another agent (or
  the same one, later) has to continue.
- A conversation is not durable state. When it ends, whatever wasn't
  written to the repository is gone.
- An LLM saying "PASS" is not verification.
- A passing test suite is not proof that the architecture is correct.
- Not every change deserves the same scrutiny — review depth should scale
  with risk, not be uniform ceremony.
- The agent or vendor you use today should be replaceable by a different
  one tomorrow, without rebuilding context by hand.

## Status

**v0.1.0 — core only.** This is BET 1 of the implementation: the minimal
end-to-end path (`install → doctor → init-project → operate → handoff →
uninstall`). No upgrades, no `gh` integration, no per-stage skills yet. See `docs/MAINTENANCE.md` for what's deliberately
out of scope for now.

## Workflow

```
DISCOVER
   ↓
SHAPE
   ↓
SPEC
   ↓
IMPLEMENT
   ↓
VERIFY
   ↓
REVIEW
   ↓
DOCUMENT
   ↓
HANDOFF / COMMIT
```

- **DISCOVER** — understand the current state before proposing changes.
- **SHAPE** — turn an ambiguous request into a bounded proposal: a Shape Up pitch in `docs/pitches/`, accepted by the author.
- **SPEC** — write down what will change and why (OpenSpec or plain prose; optional).
- **IMPLEMENT** — make the change.
- **VERIFY** — run the project's own declared command; check its exit code.
- **REVIEW** — assess the change at a depth proportional to its risk.
- **DOCUMENT** — update whatever durable docs the change affects.
- **HANDOFF / COMMIT** — persist the change in git; hand off what's incomplete.

Full definition: `methodology/OVERVIEW.md`.

## Verify is not Review

Three different questions, easy to conflate:

- **VERIFY** — Does the implementation demonstrably work?
- **REVIEW** — What defects may still exist?
- **ADVERSARIAL REVIEW** — Are the solution and its assumptions actually correct?

A passing test suite is evidence about tested behavior. It is not proof
that the architecture, assumptions, or specification are correct.

## Core principle

```
SPEC + GIT + TESTS + DOCS + HANDOFF
                 >
             AGENT MEMORY
```

Agent memory is not authoritative. Repository artifacts — not a
conversation — provide continuity across sessions, agents, and machines.
Agent-specific transfers (like Claude Code handing a session to Codex) are
accelerators when available; they are never the durable mechanism itself.

## Risk-aware review

```
LOW
  → verify

MEDIUM
  → verify + review

HIGH
  → verify + independent/deeper review

CRITICAL
  → verify + adversarial review + explicit human approval
```

The goal is proportional rigor, not ceremony for its own sake. In v0.1.0,
CRITICAL approval is mechanically enforced (a CRITICAL handoff refuses
to write without `--approved-by`, recorded durably outside `HANDOFF.md`).
`engineering-workflow verify` runs the declared command and retains its
latest result; handoff generation can require clean, current VERIFY evidence
with `--require-verify` (otherwise checks are advisory). See
[`docs/OPERATIONS.md`](docs/OPERATIONS.md).
LOW/MEDIUM/HIGH review depth is a documented convention, not yet
script-enforced. Full table and rules: `methodology/RISK-MODEL.md`.

## Requirements

- `bash` (3.2+, the version macOS ships by default — nothing here needs bash 4+)
- `git`
- `jq` — **required**, not optional. macOS: `brew install jq`. Debian/Ubuntu: `apt-get install -y jq`.

Everything else — Claude Code, Codex, OpenSpec, `codex-plugin-cc` — is
optional. `doctor.sh` tells you what's present without ever failing
because an optional capability is missing.

## Quick start

```bash
git clone <this-repo> engineering-workflow
cd engineering-workflow
./scripts/install.sh
./scripts/doctor.sh
```

See `docs/INSTALL.md` for the full install/uninstall procedure. To use it
on a project, see **Starting a new project** below.

## Starting a new project

```bash
git init
engineering-workflow init .
```

Then, as an opening message to whichever agent you're working with:

> I want to build \<idea\>.
>
> Use engineering-workflow.
>
> Start with DISCOVER. Do not implement yet.

This is a plain conversational opener, not a special command — it works
because `AGENTS.md` (generated by `init`, and imported by `CLAUDE.md`)
already tells the agent to read the contract, the pitch for the current
work, git history, and any handoff before doing anything else.

From there, a deliverable goes like this:

1. **Shape** it as a pitch in `docs/pitches/<ID>.md` (template:
   `templates/PITCH.md.template`). An agent may draft it; you accept it.
   Its "Bridge to E-W" sets the risk, what "done" means, and the project
   conventions, which go into `AGENTS.md`.
2. **Build** it inside the pitch's scope.
3. **Close** it: commit the code, run `engineering-workflow verify .` and
   `engineering-workflow handoff generate . --stage commit`, then commit
   `.engineering-workflow/VERIFY.json` and `HANDOFF.md`. A commit of only
   those records keeps the evidence current, so it travels to your other
   machines with `git pull`.

For risk gates and the full handoff protocol, see
`docs/ENGINEERING-WORKFLOW-HANDBOOK.md` and `docs/OPERATIONS.md`.

## Layout

```
methodology/   core lifecycle + risk model — agnostic, no agent mentioned
contract/      the workflow.config.json schema/example a project provides
adapters/      per-agent glue (claude-code, codex, generic fallback)
bin/           the `engineering-workflow` dispatcher installed on PATH
scripts/       deterministic bash tooling: install, doctor, init, handoff
templates/     HANDOFF.md and .gitignore templates
tests/         self-contained bash tests, run via tests/run.sh
docs/          INSTALL / OPERATIONS / MAINTENANCE / PORTABILITY / TROUBLESHOOTING / ENGINEERING-WORKFLOW-HANDBOOK
```

This repo is itself governed by the methodology (`AGENTS.md`, `CLAUDE.md`,
`.engineering-workflow/` at the root) — safe to ignore if you're just here
to read the code. See **Dogfooding** below for what that's actually used for.

## Dogfooding

`engineering-workflow` is developed using `engineering-workflow`. BET 1's
closure ran through this validated cycle repeatedly:

```
REVIEW FINDING ACCEPTED
        ↓
    IMPLEMENT
        ↓
     VERIFY
        ↓
   RE-REVIEW
```

This isn't a marketing claim — it's the actual validation practice: every
accepted finding from self-review, `/codex:review`, or
`/codex:adversarial-review` during this project's own development went
through exactly this loop before being considered resolved.

## Design constraints (why it looks like this)

- Durable state lives in the target project's repository — see **Core
  principle** above.
- `HANDOFF.md` is disposable. Durable approvals (e.g. for CRITICAL-risk
  work) are written to a separate, append-only file
  (`.engineering-workflow/APPROVALS.log`), never only to `HANDOFF.md`.
- Nothing here merges into a pre-existing `AGENTS.md`/`CLAUDE.md`
  automatically. If one already exists and isn't ours, `init-project.sh`
  backs it up, writes a separate proposal, and stops with an explicit
  conflict (exit code 2) — see `docs/OPERATIONS.md`.
- Every project vendors its own copy of the contract and methodology
  (`.engineering-workflow/`), so it stays usable even on a machine where
  this repo isn't cloned.

## Current limitations

- v0.1.0 is early and experimental.
- **macOS and Ubuntu Server 24.04.4 LTS (x86_64) have been empirically
  validated** (the latter by BET 2: bash 5.2.21, git 2.43.0, jq 1.7,
  kernel 6.8). Ubuntu Desktop remains a design target not yet
  independently validated — see `docs/PORTABILITY.md` for the
  authoritative portability record.
- Other deferred capabilities (upgrade automation, `gh` integration,
  per-stage skills, mechanical LOW/MEDIUM/HIGH enforcement) are documented in `docs/MAINTENANCE.md`.

## Language

### Why is the project written primarily in English?

This is intentional.

Much of the vocabulary used in software engineering, AI-assisted
development, and coding-agent workflows has no widely accepted Spanish
equivalent, or loses precision when translated. Examples include:

- dogfooding
- handoff
- rollback
- review gate
- runtime
- tooling
- workflow

The project comes from a Spanish-speaking context, but preserves English
technical terminology when that improves precision, compatibility with
the tools involved, and consistency with the broader engineering
ecosystem. Discussion and contributions in either English or Spanish are
welcome.

## Philosophy

`engineering-workflow` is not intended to become another large
development framework.

Priorities: **simple · explicit · portable · versioned · testable · agent-agnostic**

The methodology should help build software. If operating the methodology
costs more than the risk it controls, the methodology is being used
incorrectly.

## Contributing

This is an early project. Especially valuable right now:

- bug reports
- criticism
- real-world dogfooding
- tests on different operating systems
- different coding agents
- real handoffs between tools

## Documentation

- `docs/ENGINEERING-WORKFLOW-HANDBOOK.md` — the full manual (LEARN / OPERATE / MAINTAIN)
- `docs/INSTALL.md` — install/uninstall procedure
- `docs/OPERATIONS.md` — day-to-day usage: init, handoff, risk gates, approvals
- `docs/MAINTENANCE.md` — versioning, upgrades, what's out of scope
- `docs/PORTABILITY.md` — OS support and dependency policy
- `docs/TROUBLESHOOTING.md` — common issues
- `methodology/OVERVIEW.md` — full lifecycle and principles
- `methodology/RISK-MODEL.md` — risk table, gates, and finding-handling protocol
