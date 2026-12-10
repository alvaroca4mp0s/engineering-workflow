# EW-CI-01 — A macOS CI job that does not block work

Status: accepted 2026-12-10 — implemented on `feat/ew-ci-01`
Risk: MEDIUM (confirmed by the author on acceptance)
Base commit: `952b146` (main)

## Problem

The CI (`.github/workflows/test.yml`) runs the suite on every push, on
Ubuntu 24.04 (bash 5.2) and on macOS with `/bin/bash` 3.2, the minimum E-W
promises. On 2026-12-10 the macOS job became the bottleneck:

- two long queues (about 10 and 15 minutes) before it started;
- run 48575325989 (`feat/ew-meth-05`): the macOS job was cancelled three
  times with "The job was not acquired by Runner of type hosted even
  after multiple attempts". It never executed. GitHub's own annotation:
  "Due to capacity constraints, jobs targeting macOS arm64 runners may
  experience longer queue times."
- EW-METH-05 was integrated on local evidence instead: VERIFY on the
  author's Mac (`/bin/bash` 3.2.57), recorded in `VERIFY.json`.

It runs too often for what it adds. The usual flow pushes each change
three times (the branch, the records commit, the merge to `main`), and
every push queues a macOS job: of the last 14 runs, 6 were on `main` and
8 on branches. Meanwhile the author's Mac is itself macOS with bash 3.2
and the BSD tools, the exact target of that job, and runs VERIFY before
every merge.

## Appetite

Small batch: under one session. It is a dozen lines of YAML and one
paragraph of docs.

## Solution

1. **Ubuntu on every push, as today.** It is fast and reliable, and it is
   the only check of bash 5.2 and GNU tools, which the author's Mac cannot
   give.
2. **macOS only where it adds something:** on pushes to `main` and on
   demand (`workflow_dispatch`, a button in GitHub's Actions tab). Branch
   pushes do not queue it. Before a merge, the bash 3.2 and BSD check is
   VERIFY on the author's Mac, the same rule used for EW-METH-05, now
   written down instead of improvised.
3. **Fail fast instead of waiting forever:** `timeout-minutes` on the
   macOS job, so a run without a runner ends as a clear failure instead
   of hanging for 45 minutes.
4. **Docs:** `docs/MAINTENANCE.md` says which check covers what: Ubuntu
   CI on every push, macOS CI on `main`, the author's Mac VERIFY before
   merging.

## Rabbit holes

- **Moving to an Intel image** (`macos-15-intel`, `macos-26-intel`). It
  is a different pool and might queue less, but Intel macOS images are
  on their way out, and nothing shows the queue is shorter. Not a fix,
  a bet.
- **Testing bash 3.2 inside Ubuntu** (the `bash:3.2` Docker image or a
  build from source). It covers the bash version but on Alpine or GNU
  tools, not the BSD tools the Mac has. It would look like coverage and
  miss half of what the macOS job checks.
- **Paying for larger runners.** Out of proportion for a personal tool.
- **Making macOS a required check** in branch protection. With runners
  this unreliable, it would block `main` for reasons that are not the
  code's.

## No-gos

- Removing the macOS job. On `main` it is still the independent check
  that does not depend on the author running VERIFY.
- Changing the suite, the scripts, or the methodology.
- A matrix of several macOS versions.

## Bridge to E-W

- **Risk:** proposed MEDIUM. `RISK-MODEL.md` lists "infrastructure" as
  HIGH, and a CI workflow could be read that way. It is proposed MEDIUM
  because it deploys nothing, touches no production system, and a
  mistake only changes which tests run, which the next push shows. The
  rule "escalate, don't downgrade" applies: the author confirms MEDIUM or
  raises it to HIGH (which would add a design doc and an independent
  review).
- **Done means:**
  - a branch push runs only the Ubuntu job (checked in the Actions tab);
  - a push to `main` runs both jobs, and the macOS job, when GitHub gives
    it a runner, passes on bash 3.2 (or ends at the timeout, with a
    clear failure, if it never gets one);
  - `workflow_dispatch` appears as "Run workflow" in GitHub;
  - `./tests/run.sh` green locally (the suite does not change).
- **Conventions this pitch sets:**
  - Before merging to `main`, VERIFY passes on the author's Mac (bash
    3.2, BSD tools). *(agent: proposed from the EW-METH-05 decision; the
    author ratifies it by accepting)*

## Decision

- 2026-12-10, Álvaro: accepted as written: risk MEDIUM, and the merge
  convention ratified.
- 2026-12-10, implementation finding: item 3 was wrong about what a
  timeout does. GitHub's `timeout-minutes` counts from when the job
  starts on a runner, not while it waits in the queue, so it cannot end
  a job that never gets a runner (GitHub itself gave up after about 15
  minutes on 2026-12-10). The timeout stays as a guard against a hung
  run; the docs and the workflow comment say what it does not do.
