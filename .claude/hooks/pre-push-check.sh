#!/usr/bin/env bash
# PreToolUse hook for Bash: guard `git push`.
#
# Claude Code passes the tool call as JSON on stdin. If the command is a git
# push, this runs the merchant console's tests and production build. If either
# fails, it exits 2: Claude Code blocks the push and shows Claude the message
# on stderr. Anything else, or a push whose checks pass, exits 0 and goes
# through the normal permission flow unchanged.

set -uo pipefail

input="$(cat)"
command="$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)"

# A git push as a command of its own: at the start of the line or after `&&`,
# `;`, `|` or `(`, including `git -C dir push` and `git -c key=value push`.
# Text that merely mentions it, such as `echo git push`, does not match.
push_re='(^|[;&|(])[[:space:]]*git([[:space:]]+-[cC][[:space:]]+[^[:space:]]+|[[:space:]]+--[a-z-]+(=[^[:space:]]+)?)*[[:space:]]+push([[:space:];&|)]|$)'
if ! printf '%s' "$command" | grep -Eq "$push_re"; then
  exit 0
fi

# Repository root is two levels above this script (.claude/hooks/).
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
app="$root/build-battle/merchant-console"
logs="${TMPDIR:-/tmp}/pre-push-check"
mkdir -p "$logs"
test_log="$logs/test.log"
build_log="$logs/build.log"

if [ ! -d "$app" ]; then
  echo "pre-push-check: push blocked. App directory not found: $app" >&2
  exit 2
fi

if [ ! -d "$app/node_modules" ]; then
  {
    echo "pre-push-check: push blocked. Dependencies are not installed in $app,"
    echo "so the tests and build cannot run. Install them, then push again:"
    echo "  (cd \"$app\" && npm ci)"
  } >&2
  exit 2
fi

failed=()

if ! (cd "$app" && npm test) >"$test_log" 2>&1; then
  failed+=("tests (npm test)|$test_log")
fi

if ! (cd "$app" && npm run build) >"$build_log" 2>&1; then
  failed+=("build (npm run build)|$build_log")
fi

if [ ${#failed[@]} -eq 0 ]; then
  exit 0
fi

{
  echo "pre-push-check: push blocked. The following failed in $app:"
  for entry in "${failed[@]}"; do
    name="${entry%%|*}"
    log="${entry#*|}"
    echo "  - $name"
    echo "      see the output: cat \"$log\""
    echo "      last lines:"
    tail -n 8 "$log" | sed 's/^/        /'
  done
  echo "Fix the failure and push again."
} >&2
exit 2
