#!/usr/bin/env bash
# init-project.sh: on a clean git project, creates the expected files, all
# marked as engineering-workflow-managed.
set -u
TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$TESTS_DIR/.." && pwd)
. "$TESTS_DIR/lib/assert.sh"
. "$TESTS_DIR/lib/fixtures.sh"

FAILED=0
export HOME
HOME=$(ew_test_mk_home)
PROJ=$(mktemp -d)/proj
ew_test_mk_git_project "$PROJ"

# init-project.sh on a non-git dir must fail hard
NON_GIT=$(mktemp -d)
"$REPO_ROOT/scripts/init-project.sh" "$NON_GIT" >/tmp/ew_test_init_nongit.out 2>&1
rc_nongit=$?
assert_eq 1 "$rc_nongit" "init-project on non-git dir must exit 1" || FAILED=1

out=$("$REPO_ROOT/scripts/init-project.sh" "$PROJ" 2>&1)
rc=$?
assert_eq 0 "$rc" "init-project.sh exit code on clean project" || FAILED=1

assert_file_exists "$PROJ/.engineering-workflow/VERSION" || FAILED=1
assert_eq "$(cat "$REPO_ROOT/VERSION")" "$(cat "$PROJ/.engineering-workflow/VERSION")" "vendored VERSION matches clone" || FAILED=1

assert_file_exists "$PROJ/.engineering-workflow/.gitignore" || FAILED=1
assert_contains "$PROJ/.engineering-workflow/.gitignore" "backups/" || FAILED=1
assert_contains "$PROJ/.engineering-workflow/.gitignore" "proposals/" || FAILED=1

assert_file_exists "$PROJ/.engineering-workflow/workflow.config.json" || FAILED=1
jq empty "$PROJ/.engineering-workflow/workflow.config.json" 2>/dev/null
assert_eq 0 $? "workflow.config.json is valid JSON" || FAILED=1
proj_name=$(jq -r '.project_name' "$PROJ/.engineering-workflow/workflow.config.json")
assert_eq "proj" "$proj_name" "project_name derived from directory name" || FAILED=1

assert_file_exists "$PROJ/AGENTS.md" || FAILED=1
assert_contains "$PROJ/AGENTS.md" "engineering-workflow:managed" || FAILED=1
assert_file_exists "$PROJ/CLAUDE.md" || FAILED=1
assert_contains "$PROJ/CLAUDE.md" "engineering-workflow:managed" || FAILED=1

assert_file_exists "$PROJ/.engineering-workflow/HANDOFF.md" || FAILED=1
assert_contains "$PROJ/.engineering-workflow/HANDOFF.md" "Stage: init" || FAILED=1

# EW-METH-03: the author writes the first pitch; init only points at the
# template (which must exist) and both adapters send agents to docs/pitches/
[ ! -e "$PROJ/docs/pitches" ] || { echo "  ASSERT FAIL: init must not create docs/pitches/"; FAILED=1; }
echo "$out" | grep -qF "templates/PITCH.md.template" || { echo "  ASSERT FAIL: init must point at the pitch template"; FAILED=1; }
assert_file_exists "$REPO_ROOT/templates/PITCH.md.template" || FAILED=1
assert_contains "$PROJ/AGENTS.md" "docs/pitches/" || FAILED=1
# EW-METH-05: CLAUDE.md imports AGENTS.md instead of copying it; it keeps
# the managed marker (so re-init still recognizes it) and no copied rules
grep -qx "@AGENTS.md" "$PROJ/CLAUDE.md" || { echo "  ASSERT FAIL: CLAUDE.md must import @AGENTS.md on its own line"; FAILED=1; }
assert_not_contains "$PROJ/CLAUDE.md" "Risk gates (see" || FAILED=1

# the project must be self-contained: methodology is vendored, not just
# referenced by an unfilled placeholder pointing outside the project
assert_file_exists "$PROJ/.engineering-workflow/methodology/OVERVIEW.md" || FAILED=1
assert_file_exists "$PROJ/.engineering-workflow/methodology/RISK-MODEL.md" || FAILED=1
assert_eq "$(cat "$REPO_ROOT/methodology/OVERVIEW.md")" "$(cat "$PROJ/.engineering-workflow/methodology/OVERVIEW.md")" "vendored OVERVIEW.md matches clone" || FAILED=1
# RUNBOOK.md is created from the template, and never overwritten on re-init
assert_file_exists "$PROJ/RUNBOOK.md" || FAILED=1
assert_eq "$(cat "$REPO_ROOT/templates/RUNBOOK.md.template")" "$(cat "$PROJ/RUNBOOK.md")" "RUNBOOK.md created from template" || FAILED=1
printf '%s\n' "# Hand-written runbook" > "$PROJ/RUNBOOK.md"
"$REPO_ROOT/scripts/init-project.sh" "$PROJ" >/dev/null 2>&1
assert_eq "# Hand-written runbook" "$(cat "$PROJ/RUNBOOK.md")" "existing RUNBOOK.md left untouched on re-init" || FAILED=1

assert_not_contains "$PROJ/AGENTS.md" "<path to engineering-workflow clone>" || FAILED=1
assert_contains "$PROJ/AGENTS.md" ".engineering-workflow/methodology/OVERVIEW.md" || FAILED=1
assert_not_contains "$PROJ/CLAUDE.md" "<path to engineering-workflow clone>" || FAILED=1
# CLAUDE.md reaches the vendored methodology through its @AGENTS.md import
# (EW-METH-05); AGENTS.md carries the pointer, asserted just above.
grep -qx "@AGENTS.md" "$PROJ/CLAUDE.md" || FAILED=1

if [ "$FAILED" -eq 0 ]; then
  echo "PASS test_init_project"
else
  echo "FAIL test_init_project"
fi
exit "$FAILED"
