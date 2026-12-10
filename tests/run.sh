#!/usr/bin/env bash
# Runs every tests/test_*.sh in isolation and reports a summary. Each test
# manages its own throwaway HOME/project — nothing here touches the real
# environment. Bash-only, no bats-core or other test-framework dependency.
set -u

TESTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

total=0
failed=0
failed_names=""

for t in "$TESTS_DIR"/test_*.sh; do
  name=$(basename "$t")
  total=$((total + 1))
  echo "=== $name ==="
  if bash "$t"; then
    :
  else
    failed=$((failed + 1))
    failed_names="$failed_names $name"
  fi
  echo
done

# Optional lint. Advisory only: it reports findings but never changes the
# suite's exit code, so a missing or newer shellcheck cannot break VERIFY.
REPO_ROOT=$(cd "$TESTS_DIR/.." && pwd)
echo "=== shellcheck (advisory) ==="
if command -v shellcheck >/dev/null 2>&1; then
  if (cd "$REPO_ROOT" && shellcheck -x -S warning bin/engineering-workflow \
      scripts/*.sh scripts/handoff/*.sh scripts/lib/*.sh); then
    echo "shellcheck: no warnings"
  else
    echo "shellcheck: findings above (advisory, not counted as failures)"
  fi
else
  echo "shellcheck not installed — skipped (see docs/MAINTENANCE.md)"
fi
echo

echo "-----------------------------------------"
echo "Total: $total  Failed: $failed"
if [ "$failed" -gt 0 ]; then
  echo "Failing tests:$failed_names"
  exit 1
fi
echo "All tests passed."
exit 0
