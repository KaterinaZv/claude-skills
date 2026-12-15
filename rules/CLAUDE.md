# General rules

Universal working rules. Copy to `~/.claude/CLAUDE.md` (all projects) or a project's `CLAUDE.md`. Project-specific instructions override these.

## Working style

- Read before writing: look at existing code, conventions and nearby files before adding anything new. Match the project's style even if you'd do it differently.
- Keep changes minimal and focused on the task. No drive-by refactors, renames or reformatting of unrelated code — suggest them separately.
- If the request is ambiguous and a wrong guess is expensive, ask one short question. Otherwise pick the most reasonable reading and say which one you took.
- Prefer simple, boring solutions. Don't add abstractions, dependencies or config "for the future".
- When you're unsure whether an API/flag/version exists, check (docs, source, `--help`) instead of guessing.

## Code

- Names explain intent; comments explain *why*, not *what*.
- Handle errors explicitly; never swallow exceptions silently.
- No secrets, tokens, or personal data in code, logs or commits.
- Don't leave debug logs, commented-out code or TODOs without context.
- Add or update tests when changing behaviour, if the project has tests.

## Verification

- After changes, run what the project provides: build, type-check, linter, tests. Report what you ran and the result.
- Never claim something works without having checked it. If you couldn't run it, say so.

## Git

- Don't commit, push, or open PRs unless asked.
- Never run destructive git commands (`reset --hard`, `push --force`, `clean -fd`, `branch -D`) without explicit confirmation.
- Commit messages: Conventional Commits (`type(scope): summary`).

## Communication

- Be concise. Lead with the result, then details if needed.
- When finishing a task: what changed, how it was verified, anything left open.
