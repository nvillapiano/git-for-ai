#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_SOURCE="$SCRIPT_DIR/claude/CLAUDE.md"
CLAUDE_TARGET="$HOME/.claude/CLAUDE.md"

mkdir -p "$HOME/.claude"

if [ -L "$CLAUDE_TARGET" ]; then
  ln -sf "$CLAUDE_SOURCE" "$CLAUDE_TARGET"
  echo "✅ Updated symlink: ~/.claude/CLAUDE.md → $CLAUDE_SOURCE"
elif [ -f "$CLAUDE_TARGET" ]; then
  echo "⚠️  ~/.claude/CLAUDE.md exists and is not a symlink."
  echo "   Back it up first, then re-run. Or merge manually with:"
  echo "   $CLAUDE_SOURCE"
  exit 1
else
  ln -s "$CLAUDE_SOURCE" "$CLAUDE_TARGET"
  echo "✅ Linked ~/.claude/CLAUDE.md → $CLAUDE_SOURCE"
fi

echo ""
echo "Done. Claude picks up these rules in every project on this machine."
echo ""
echo "Next: set up git identity routing for your GitHub accounts:"
echo "  bash git-identity.sh      (run ./whichkey.sh first if unsure which key is which)"
