#!/usr/bin/env bash
# ew_render_template: values are inserted literally. A value must never be
# altered by shell replacement syntax (bash >= 5.2 patsub_replacement turns
# an unquoted '&' into the matched placeholder) and must never be rescanned
# for other placeholders.
set -u
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$TESTS_DIR/.." && pwd)
. "$TESTS_DIR/lib/assert.sh"
. "$REPO_ROOT/scripts/lib/common.sh"

FAILED=0
WORK=$(mktemp -d)
tpl="$WORK/tpl"
out="$WORK/out"
printf 'note=__NOTE__\nstatus=__GIT_STATUS__\nunknown=__NOT_A_KEY__\n' > "$tpl"

ew_render_template "$tpl" "$out" "NOTE=tests & docs __GIT_STATUS__ \\& done" \
  "GIT_STATUS=line one
line two"
rc=$?
assert_eq 0 "$rc" "render exit code" || FAILED=1
expected='note=tests & docs __GIT_STATUS__ \& done
status=line one
line two
unknown=__NOT_A_KEY__'
assert_eq "$expected" "$(cat "$out")" "literal values, single pass" || FAILED=1

# end-to-end: a handoff note with '&' survives generate-handoff.sh
export HOME
HOME=$(mktemp -d)
. "$TESTS_DIR/lib/fixtures.sh"
PROJ="$WORK/proj"
ew_test_mk_git_project "$PROJ"
"$REPO_ROOT/scripts/init-project.sh" "$PROJ" >/dev/null 2>&1
"$REPO_ROOT/scripts/handoff/generate-handoff.sh" "$PROJ" --stage implement \
  --note "fix A & B; see __GIT_STATUS__" >/dev/null 2>&1
assert_contains "$PROJ/.engineering-workflow/HANDOFF.md" "fix A & B; see __GIT_STATUS__" || FAILED=1

if [ "$FAILED" -eq 0 ]; then
  echo "PASS test_render_template"
else
  echo "FAIL test_render_template"
fi
exit "$FAILED"
