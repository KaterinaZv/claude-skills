---
name: pr-description
description: Write a pull request title and description from the current branch's changes. Use when the user asks to open a PR, write a PR description, or summarize a branch for review.
---

# Pull request description

## Steps

1. Detect the base branch (`git remote show origin | grep 'HEAD branch'`, fall back to `main`/`master`).
2. Gather context: `git log --oneline <base>..HEAD`, `git diff --stat <base>...HEAD`, then the full diff.
3. Check for a template: `.github/pull_request_template.md` or `.github/PULL_REQUEST_TEMPLATE/`. If one exists, fill it instead of the format below.
4. Look for a linked issue in branch name or commits (`feature/123-...`, `#123`, `PROJ-123`).
5. Draft title + body, show them to the user. Create the PR (`gh pr create --title ... --body-file -`) only when asked.

## Title

Same style as a commit summary: `<type>(<scope>): <summary>`, ≤ 72 chars, imperative.

## Body

```markdown
## What
One or two sentences: what changes for the user / system.

## Why
The problem or goal. Link the issue: Closes #123.

## How
Key implementation decisions and anything non-obvious. Skip if trivial.

## Testing
How it was verified: tests added, manual steps, devices/platforms checked.

## Screenshots / video
For UI or gameplay changes. Before/after if relevant.

## Notes for reviewers
Risky areas, things to look at first, follow-ups intentionally left out.
```

## Rules

- Describe the change, not the commit history ("fixed typo", "address review" commits don't belong here).
- Call out breaking changes, migrations, new env vars/config, and new dependencies explicitly.
- Keep it scannable — a reviewer should get the gist in 20 seconds.
- Don't invent testing that wasn't done; if nothing was tested, say so.
