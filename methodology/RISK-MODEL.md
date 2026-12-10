# Risk Model

Every unit of work declares a risk level. The level determines which gates
must pass before the work is considered done. Risk is declared explicitly
(in `workflow.config.json` defaults, or per-change via the handoff tooling)
— it is never silently inferred by an agent without leaving a record of
the decision.

| Level | Examples | Required gates |
|---|---|---|
| **LOW** | Documentation, comments, trivial/cosmetic changes, non-functional config | `verify` |
| **MEDIUM** | Ordinary application code, no security/data/infra boundary crossed | `verify` + self-review against the deslop checklist (below) |
| **HIGH** | Persistence/schema changes, security-relevant code, infrastructure, code that writes to external systems or devices | `verify` + independent review **in a fresh context** + design doc (see `OVERVIEW.md`) |
| **CRITICAL** | Production data, privilege escalation, production deployment, recovery/rollback procedures, code that acts on physical processes or equipment in operation | HIGH gates, with an adversarial review + **explicit human approval, recorded as a durable artifact** |

## Rules

- **Classify by what the change can affect, not by its technology.**
  Reading is lower risk than writing; writing to a test system is lower
  than writing to one in operation. The same rule covers a write to a
  PLC in a plant and a publish to a live online store.
- **Gates are deterministic where possible.** `verify` always means: run
  the project's declared command and check its exit code. It never means
  an agent asserting success.
- **CRITICAL approval must be durable and separate from `HANDOFF.md`.**
  `HANDOFF.md` is disposable (see `OVERVIEW.md` principle 7); an approval
  for CRITICAL work must not live only there. The reference implementation
  in this repository appends CRITICAL approvals to
  `.engineering-workflow/APPROVALS.log` inside the target project (an
  append-only, durable file — see `docs/OPERATIONS.md`). A commit trailer
  (e.g. `Approved-by:`) is an acceptable alternative or complement.
  **This mechanism records accountability, not identity.** `--approved-by`
  is a free-text name the caller supplies — it is not authenticated, not
  signed, and does not by itself prove a human (rather than an agent
  typing a plausible-looking name) approved anything. Treat it as
  equivalent in trust to a git commit's author field: durable, attributable
  after the fact, but not cryptographic proof. For CRITICAL work where
  that distinction matters, pair it with a real external approval channel
  your team already trusts (a protected PR review, a signed commit, a
  ticket sign-off) — this tool does not provide identity verification and
  does not claim to.
- **Independent review** means a reviewer that did not write the change:
  another agent, another person, or a dedicated adversarial-review pass.
  Self-review by the same agent that implemented the change does not
  satisfy HIGH or CRITICAL.
- **Fresh context** means the reviewer receives the design doc and the
  commit under review — never the implementer's conversation or
  conclusions. A second pass in the same session is not independent. If no
  fresh-context reviewer is available, record "independent review pending"
  and do not close the work as HIGH or CRITICAL.
- Every review — self or independent — applies the deslop checklist.

## Deslop checklist

AI-generated code fails in recognizable ways ("AI slop"). Every review
from MEDIUM up asks these six questions; a "no" is a finding:

1. **No redundancy.** Did something in the repo already do this? Search
   before writing, and say where you searched.
2. **No overengineering.** Is this the simplest solution that meets the
   spec? Every new abstraction, file, or dependency has a concrete reason,
   not "in case we need it later".
3. **No noise.** No comments that restate the code, no generic names
   (`data`, `helper`, `utils2`), no dead or unrequested code.
4. **Follows the repo's patterns.** As declared in the project's
   `AGENTS.md`. Breaking a pattern is an explicit, written decision.
5. **No silent errors.** No empty `catch`, no swallowed exit codes, no
   types that hide failure (e.g. `any`, unexplained `# type: ignore`).
   Every failure surfaces with its stable error code and has a row in the
   project's `RUNBOOK.md` fault table, if the project has one.
6. **Every claim has evidence.** Each statement about the change points to
   a command and its output, or to a `file:line`.
- **Escalate, don't downgrade.** If unsure between two levels, use the
  higher one. The cost of an unnecessary review pass is much lower than
  the cost of an unreviewed CRITICAL change.
- **Risk level is a property of the change, not of the agent.** The same
  gates apply regardless of which agent or human performs the work.

## Handling review findings

A review (self-review, another agent, or an adversarial pass) produces
findings. Each finding gets exactly one of three outcomes — never left
ambiguous:

- **ACCEPT** — it's a real defect in scope. Reopen IMPLEMENT for that
  finding only, apply the minimal fix, run VERIFY again with real
  evidence (exit code, not assertion), then RE-REVIEW the fix. Do not
  proceed past this finding until the re-review comes back clean.
- **REJECT** — not a real defect, out of scope, or a deliberate trade-off.
  Document the rationale (in the commit message, an ADR, or the
  conversation record) instead of fixing it. Silently ignoring a finding
  is not the same as rejecting it — the reasoning must be written down.
- **HUMAN DECISION** — the finding is real but the right response depends
  on a judgment call only a human can make (scope, priority, risk
  tolerance). Stop and ask; do not decide unilaterally.

A finding that is ACCEPTED and left unresolved blocks closing the work,
regardless of risk level — see `OVERVIEW.md`'s Definition of Done.
