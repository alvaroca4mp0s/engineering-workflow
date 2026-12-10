# Maintenance

## Versioning

`VERSION` at the repo root is the single source of truth for this clone's
version (semver). `init-project.sh` copies it into each project's
`.engineering-workflow/VERSION` at init time ("vendoring" — see
`docs/PORTABILITY.md`).

## Upgrades are explicit (v1 has no automated upgrade path)

`doctor.sh` and `init-project.sh` will tell you when a project's vendored
version differs from the clone's `VERSION`, but **nothing upgrades a
project automatically**. As of v0.1.0 there is no `upgrade` subcommand at
all — bumping a project to a newer methodology version is a manual
operation: re-run `init-project.sh` (it will treat already-managed files
as up to date and only report the version mismatch), and manually review
`methodology/`, `contract/`, and the adapter templates for changes you
want to pull in. An explicit, scripted upgrade path is planned for a later
bet — do not assume one exists yet.

## Running the tests

```bash
./tests/run.sh
```

Self-contained bash, no `bats-core` or other test-framework dependency.
Every test creates its own throwaway `$HOME` and, where needed, its own
throwaway git project (via `tests/lib/fixtures.sh`) — the suite never
touches your real `~/.local/bin`, `~/.config`, or any real project.

Add a new test by dropping a `tests/test_*.sh` file that sources
`tests/lib/assert.sh` and `tests/lib/fixtures.sh`, sets its own `$HOME`,
and exits non-zero on failure — `tests/run.sh` picks it up automatically.

If `shellcheck` is on PATH, `tests/run.sh` also lints `bin/` and
`scripts/` at warning level. The lint is advisory: findings are printed
but never fail the suite. Install it with `brew install shellcheck`
(macOS) or `apt-get install -y shellcheck` (Debian/Ubuntu).

The minimum is bash 3.2; nothing requires a newer bash. Still, some
expansions behave differently on bash >= 5.2 (see
`tests/test_render_template.sh`), so both ends of the range are checked
(EW-CI-01):

| Check | Covers | When |
|---|---|---|
| CI, Ubuntu 24.04 (`.github/workflows/test.yml`) | bash 5.2, GNU tools | every push and pull request |
| CI, macOS with the system `/bin/bash` | bash 3.2, BSD tools | pushes to `main`; on demand with "Run workflow" in the Actions tab |
| VERIFY on the author's Mac | bash 3.2, BSD tools | before every merge to `main` |

The macOS CI job is not run on branch pushes because GitHub's macOS arm64
runners are scarce: on 2026-12-10 a job was cancelled three times without
ever getting a runner. Its timeout guards a hung run; it does not shorten
the wait for a runner, which GitHub does not count.

## VERIFY evidence (EW-GOV-01B)

`scripts/verify-project.sh` executes the trusted contract command and
atomically replaces `.engineering-workflow/VERIFY.json` with its latest
result. `tests/test_verify_evidence.sh` covers preflight rejection, exact
command and cwd, PASS/FAIL exit codes, dirty/stale/malformed evidence,
strict handoff write protection, rename failure and dispatcher symlinks.
The ten pre-existing suites remain unchanged. Run `./tests/run.sh` and the
contract's build command after modifying the runner or evidence checks.

The default scoped ignore template is unchanged: VERIFY.json is not ignored
by E-W, while backups/proposals remain local. Broader project ignores are
preserved. Evidence is unsigned, replaceable, and has no retention history
or concurrency lock. Generation checks remain advisory unless explicitly
requested via `--require-verify`; review depth is not enforced. Full behavior
and trust boundaries: `docs/OPERATIONS.md`.

## What's deliberately out of scope in v0.1.0 (BET 1)

Per the approved design, do not add these without a deliberate new bet:

- `gh`/GitHub integration (PR creation, issue linking)
- Automated/complex upgrade tooling
- Global hooks
- Deep OpenSpec scaffolding (only `spec_tool.type` is recognized so far)
- Per-stage Claude Code skills (only `CLAUDE.md`/`AGENTS.md` templates exist)
- Mechanical enforcement of LOW/MEDIUM/HIGH review depth (only CRITICAL's
  approval gate is scripted so far)
- A general-purpose JSON Schema engine (version-1 required fields and
  enums are now validated directly with jq; see `docs/OPERATIONS.md`)

## Compatibility constraints to preserve

- All scripts under `scripts/` and `bin/` must remain bash 3.2-compatible
  (no associative arrays, no `${var,,}`, no `mapfile`) — macOS ships 3.2 by
  default and this tool must not require Homebrew bash.
- `jq` is a hard dependency by design (see the approved design decision in
  project history) — do not add a grep/sed/awk JSON-parsing fallback.
- Tool-managed writes must stay within: `$HOME/.local/bin`,
  `$HOME/.config/engineering-workflow`, or the target project's own
  `.engineering-workflow/`/`AGENTS.md`/`CLAUDE.md`. This is what keeps
  `install.sh`/`init-project.sh`/`uninstall.sh` safe to run without a
  sandbox. The VERIFY command itself is trusted project code, executed
  without sandboxing; its filesystem effects are not restricted by E-W.
