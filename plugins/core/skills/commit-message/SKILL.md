---
name: commit-message
description: Write a git commit message for staged changes using Conventional Commits. Use when the user asks to commit, write a commit message, or describe staged changes.
---

# Commit message

## Steps

1. Run `git status` and `git diff --staged`. If nothing is staged, show `git diff` and ask which files to stage — never `git add -A` silently.
2. If the staged diff mixes unrelated changes (e.g. a refactor plus a bugfix), propose splitting it into separate commits.
3. Check the project's history (`git log --oneline -15`) and follow its existing style if it differs from the format below.
4. Write the message, show it, then commit with `git commit -F -` (heredoc) so formatting survives.

## Format

```
<type>(<optional scope>): <summary>

<optional body: why, not what>

<optional footer: BREAKING CHANGE: ..., Refs #123>
```

- **type**: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `build`, `ci`, `chore`, `style`, `revert`
- **scope**: module, package or feature folder (`auth`, `player`, `ui`). Omit if the change is global.
- **summary**: imperative mood ("add", not "added"), lowercase start, no trailing period, ≤ 72 characters.
- **body**: wrap at 72. Explain the motivation and anything a reviewer can't see from the diff (trade-offs, rejected alternatives, follow-ups).
- **breaking changes**: `!` after type/scope (`feat(api)!: ...`) and a `BREAKING CHANGE:` footer.

## Examples

```
fix(inventory): prevent duplicate items on fast double-click

The pickup handler ran twice before the first request resolved.
Guard it with an in-flight flag instead of debouncing, so the
first click still feels instant.
```

```
refactor(player): extract movement into PlayerMotor component
```

## Don't

- Don't write "update files", "fix bug", "wip".
- Don't list every changed file — the diff already does.
- Don't commit secrets, `.env`, generated build output or local IDE settings; warn if they are staged.
- Don't amend or force-push commits that are already pushed unless the user asks.
