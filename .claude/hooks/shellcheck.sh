#!/usr/bin/env bash
# PostToolUse hook: shellcheck a file Claude just edited when CI checks it, so a
# failure shows up at edit time instead of blocking a commit later.
set -euo pipefail
cd "$CLAUDE_PROJECT_DIR"
file=$(jq -r '.tool_input.file_path // empty')
case "$file" in
  "$CLAUDE_PROJECT_DIR"/bin/* | "$CLAUDE_PROJECT_DIR"/bash/*.bash | "$CLAUDE_PROJECT_DIR"/lib/kb.sh | \
    "$CLAUDE_PROJECT_DIR"/install.sh | "$CLAUDE_PROJECT_DIR"/test/smoke.sh | "$CLAUDE_PROJECT_DIR"/.claude/hooks/*.sh) ;;
  *) exit 0 ;;
esac
# Same flags as .github/workflows/test.yml; exit 2 hands the findings back to Claude.
shellcheck -s bash -x "$file" >&2 || exit 2
