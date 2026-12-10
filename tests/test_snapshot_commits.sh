#!/usr/bin/env bash
# EW-METH-04: committing E-W's own records (HANDOFF.md, VERIFY.json,
# APPROVALS.log) must not make the handoff or the VERIFY evidence stale, so
# they can travel between machines through git. Any other change, or a
# recorded commit that is not an ancestor of HEAD, still makes them stale.
set -u
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$TESTS_DIR/.." && pwd)
. "$TESTS_DIR/lib/assert.sh"
. "$TESTS_DIR/lib/fixtures.sh"

FAILED=0
export HOME
HOME=$(ew_test_mk_home)
PROJ=$(mktemp -d)/proj
EW="$PROJ/.engineering-workflow"
GEN="$REPO_ROOT/scripts/handoff/generate-handoff.sh"
READ="$REPO_ROOT/scripts/handoff/read-handoff.sh"
ERR=$(mktemp)

ew_test_mk_git_project "$PROJ"
"$REPO_ROOT/scripts/init-project.sh" "$PROJ" >/dev/null 2>&1
jq '.commands.verify = "true"' "$EW/workflow.config.json" > "$EW/c.tmp" && mv "$EW/c.tmp" "$EW/workflow.config.json"
git -C "$PROJ" add -A && git -C "$PROJ" commit -q -m "adopt E-W"
BASE=$(git -C "$PROJ" rev-parse --abbrev-ref HEAD)  # main or master, per git config

current() {  # $1 = label; neither the reader nor the strict gate may object
  "$READ" "$PROJ" >/dev/null 2>"$ERR"
  assert_not_contains "$ERR" "stale" || { echo "  ($1: reader warned)"; FAILED=1; }
  "$GEN" "$PROJ" --stage commit --require-verify >/dev/null 2>"$ERR" \
    || { echo "  ASSERT FAIL: $1: --require-verify refused: $(cat "$ERR")"; FAILED=1; }
  git -C "$PROJ" checkout -q -- .engineering-workflow/HANDOFF.md
}
stale() {  # $1 = label; both must object
  "$READ" "$PROJ" >/dev/null 2>"$ERR"
  assert_contains "$ERR" "stale handoff" || { echo "  ($1: reader silent)"; FAILED=1; }
  assert_contains "$ERR" "VERIFY evidence has stale Git HEAD" || FAILED=1
  if "$GEN" "$PROJ" --stage commit --require-verify >/dev/null 2>&1; then
    echo "  ASSERT FAIL: $1: --require-verify accepted stale evidence"; FAILED=1
  fi
}

# Verify, hand off, and commit both records: the usual end of a session.
"$REPO_ROOT/scripts/verify-project.sh" "$PROJ" >/dev/null 2>&1
"$GEN" "$PROJ" --stage commit >/dev/null 2>&1
git -C "$PROJ" add .engineering-workflow && git -C "$PROJ" commit -q -m "record verify and handoff"
current "after committing VERIFY.json and HANDOFF.md"

# A CRITICAL approval committed on its own is still only a record.
printf 'x | risk=CRITICAL | approved_by=A\n' >> "$EW/APPROVALS.log"
git -C "$PROJ" add .engineering-workflow/APPROVALS.log && git -C "$PROJ" commit -q -m "record approval"
current "after committing APPROVALS.log"

# An empty commit changes no file, so nothing verified changed either.
git -C "$PROJ" commit -q --allow-empty -m "empty"
current "after an empty commit"

# Rewritten history: the recorded commit is no longer an ancestor of HEAD.
recorded=$(jq -r '.git_head' "$EW/VERIFY.json")
git -C "$PROJ" checkout -q -b other "${recorded}^"
git -C "$PROJ" checkout -q "$BASE" -- .engineering-workflow/VERIFY.json .engineering-workflow/HANDOFF.md
git -C "$PROJ" commit -q -m "records copied onto another line"
stale "records on a branch that does not contain the recorded commit"
git -C "$PROJ" checkout -q "$BASE"

# Without jq the evidence cannot be checked: say so, never call a valid
# file "invalid" (seen on an Ubuntu machine without jq, 2026-12-10).
NOJQ=$(mktemp -d)
ln -s "$(command -v git)" "$NOJQ/git"
nojq_out=$(PATH="$NOJQ" ; . "$REPO_ROOT/scripts/lib/common.sh"; ew_check_verify "$PROJ")
case "$nojq_out" in
  *"jq not installed"*) : ;;
  *) echo "  ASSERT FAIL: without jq expected 'jq not installed', got [$nojq_out]"; FAILED=1 ;;
esac
rm -rf "$NOJQ"

# Any other change makes both stale, even a one-line README edit.
printf 'one more line\n' >> "$PROJ/README.md"
git -C "$PROJ" commit -q -am "code change"
stale "after a code change"

rm -f "$ERR"
if [ "$FAILED" -eq 0 ]; then
  echo "PASS test_snapshot_commits"
else
  echo "FAIL test_snapshot_commits"
fi
exit "$FAILED"
