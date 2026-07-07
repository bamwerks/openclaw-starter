#!/usr/bin/env bash
# install.sh — Install FORGE git hooks into a repository
#
# Usage:
#   bash install.sh /path/to/repo
#   bash install.sh .           (current directory)
#   bash install.sh             (current directory, no arg)
#
# What it does:
#   - Copies hook scripts to .git/hooks/
#   - Makes them executable
#   - Reports what was installed

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_REPO="${1:-.}"
TARGET_REPO="$(cd "$TARGET_REPO" && pwd)"
HOOKS_DIR="$TARGET_REPO/.git/hooks"

HOOKS=("pre-commit" "commit-msg" "pre-push")

# ─── Validate ───────────────────────────────────────────────────────────────

if [[ ! -d "$TARGET_REPO/.git" ]]; then
  echo "❌ Error: '$TARGET_REPO' is not a git repository (no .git directory found)"
  exit 1
fi

if [[ ! -d "$HOOKS_DIR" ]]; then
  mkdir -p "$HOOKS_DIR"
fi

# ─── Install ─────────────────────────────────────────────────────────────────

echo ""
echo "Installing FORGE git hooks into: $TARGET_REPO"
echo ""

for hook in "${HOOKS[@]}"; do
  src="$SCRIPT_DIR/$hook"
  dst="$HOOKS_DIR/$hook"
  
  if [[ ! -f "$src" ]]; then
    echo "  ⚠️  Skipping $hook (source not found: $src)"
    continue
  fi
  
  # Back up existing hook if present and not one of ours
  if [[ -f "$dst" ]] && ! grep -q "FORGE" "$dst" 2>/dev/null; then
    backup="$dst.bak.$(date +%Y%m%d%H%M%S)"
    echo "  ⚠️  Backing up existing $hook → $hook.bak.*"
    mv "$dst" "$backup"
  fi
  
  cp "$src" "$dst"
  chmod +x "$dst"
  echo "  ✅ Installed $hook"
done

echo ""
echo "Done. Hooks installed in: $HOOKS_DIR"
echo ""
echo "To test:"
echo "  cd $TARGET_REPO"
echo "  git checkout -b test/hook-test"
echo "  touch test-file && git add test-file"
echo "  git commit -m 'test: no issue reference'  # should fail"
echo "  git commit -m 'test: with reference — Refs #1'  # should pass"
echo ""
