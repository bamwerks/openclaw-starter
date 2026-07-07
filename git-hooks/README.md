# Git Hooks — FORGE Governance

These hooks enforce the FORGE workflow at the Git level. They prevent the most common governance failures: committing directly to main, pushing without review, and creating changes without issue references.

## What's Included

| Hook | What it does |
|---|---|
| `pre-commit` | Blocks direct commits to `main` branch |
| `commit-msg` | Requires issue reference (`Closes #N`, `Refs #N`, or `Fixes #N`) |
| `pre-push` | Blocks direct pushes to `main` |

## Installation

```bash
# Install hooks into a single repo:
bash install.sh /path/to/your/repo

# Install into the current directory:
bash install.sh .

# Install into multiple repos:
for repo in ~/repos/*/; do
  bash install.sh "$repo"
done
```

The install script creates symlinks from `.git/hooks/` to these files, so updates to the hook scripts take effect immediately across all repos.

## Workflow This Enforces

```
1. Create an issue first
   → gh issue create --title "feat: ..." --body "..."

2. Create a branch
   → git checkout -b feat/my-feature

3. Commit with issue reference
   → git commit -m "feat: implement thing — Closes #42"

4. Push the branch (not main)
   → git push origin feat/my-feature

5. Open a PR — never push directly to main
```

## Bypassing Hooks (Emergency Only)

In a genuine emergency, hooks can be bypassed:

```bash
# Bypass pre-commit and commit-msg:
git commit --no-verify -m "hotfix: emergency fix"

# Bypass pre-push:
git push --no-verify origin main
```

**Document any bypass in the commit message or PR.** Bypasses should be exceptional, not routine.

## Customization

Edit the hook scripts directly. Common customizations:
- Change the protected branch name (`main` → `master`, `production`)
- Add additional required patterns to `commit-msg`
- Add linting or test runs to `pre-commit`
- Add CI status checks to `pre-push`
