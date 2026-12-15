---
name: code-review
description: Review a diff, branch or pull request for bugs, risks and maintainability. Use when the user asks for a code review, to check a PR, or "look over my changes".
---

# Code review

## Scope

1. Find what to review: a PR number/URL (`gh pr diff <n>`), a branch (`git diff main...HEAD`), or uncommitted changes (`git diff` + `git diff --staged`). Ask if unclear.
2. Read the full diff, then open the surrounding code for every non-trivial hunk. A diff without context hides most bugs.
3. Look for the project's own conventions (CLAUDE.md, CONTRIBUTING, linters, existing patterns) and review against those first.

## What to look for, in priority order

1. **Correctness** — logic errors, off-by-one, null/undefined, wrong conditions, unhandled errors, race conditions, broken edge cases (empty, one, many, huge).
2. **Security & data** — injection, secrets in code, missing auth checks, unsafe deserialization, PII in logs.
3. **Behavioural changes** — public API/contract changes, migrations, changed defaults, anything that breaks callers.
4. **Performance** — work in hot paths, N+1 queries, allocations in loops, missing cancellation/cleanup, leaks.
5. **Tests** — is the changed behaviour covered? Would the tests fail if the fix were reverted?
6. **Maintainability** — naming, duplication, dead code, overly clever code, missing comments on non-obvious *why*.
7. **Style** — only if it isn't enforced by a formatter/linter.

## Verify before reporting

For every finding, describe a concrete failure: input/state → wrong result. If you can't construct one, downgrade it to a question or drop it. Don't report speculative issues as bugs.

## Output

Group by severity, most severe first:

- 🔴 **Must fix** — bugs, security, data loss
- 🟡 **Should fix** — risks, missing tests, confusing code
- 🔵 **Nit / optional** — minor suggestions

Each item: `file:line` — what's wrong — why it matters — suggested fix (code snippet when short).

End with a one-line verdict (approve / approve with comments / request changes) and mention what was done well, briefly.

Don't rewrite the whole change, don't pad the review with generic advice, and don't post comments to GitHub unless asked.
