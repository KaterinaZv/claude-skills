---
name: git-workflow
description: Safe everyday git operations — branching, syncing with main, resolving merge conflicts, undoing mistakes. Use when the user asks to create a branch, rebase, merge, resolve conflicts, or undo/recover something in git.
---

# Git workflow

## Ground rules

- Run `git status` before any operation that changes history or the working tree.
- Never run destructive commands (`reset --hard`, `clean -fd`, `push --force`, `branch -D`, `checkout -- .`) without showing what will be lost and getting an explicit yes.
- Prefer `git push --force-with-lease` over `--force`, and never force-push `main`/`master`/`develop` or shared branches.
- If there are uncommitted changes before a risky operation, offer `git stash push -u -m "<reason>"` first.
- Don't commit or push unless asked. Don't change git config globally.

## Branches

- Name: `<type>/<short-kebab-description>` or `<type>/<issue-id>-<description>` — e.g. `feat/inventory-sorting`, `fix/123-null-save-file`.
- Branch from an up-to-date base: `git fetch origin && git switch -c <name> origin/main`.

## Syncing with the base branch

- Personal branch, not yet reviewed → `git rebase origin/main` (clean history).
- Branch others have pulled, or the team prefers merges → `git merge origin/main`.
- Check the repo's convention (history in `git log --graph --oneline -20`) and follow it.

## Resolving conflicts

1. `git status` to list conflicted files; `git diff --name-only --diff-filter=U`.
2. For each file, understand both sides: `git log --oneline -3 --merge -- <file>`. Don't just pick "ours" or "theirs" blindly.
3. Resolve, remove all markers (`grep -n '^<<<<<<<\|^>>>>>>>\|^=======' <file>`), build/test, then `git add` + `git rebase --continue` / `git commit`.
4. Generated or binary files (lockfiles, serialized assets): regenerate rather than hand-merge where possible; for lockfiles take the base version and reinstall.
5. If it goes badly: `git rebase --abort` / `git merge --abort` returns to the starting point.

## Undo cheatsheet

| Situation | Command |
|---|---|
| Unstage a file | `git restore --staged <file>` |
| Discard local edits to a file | `git restore <file>` *(destructive — confirm)* |
| Fix last commit message (not pushed) | `git commit --amend` |
| Undo last commit, keep changes | `git reset --soft HEAD~1` |
| Revert a pushed commit | `git revert <sha>` |
| Recover "lost" commits / branch | `git reflog`, then `git branch rescue <sha>` |
| Committed to the wrong branch | `git switch -c right-branch`, then reset the old one *(confirm)* |

When recovering, always create a rescue branch first before moving anything.
