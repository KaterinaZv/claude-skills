# claude-skills

Universal [Claude Code](https://docs.claude.com/en/docs/claude-code) skills and rules — for everyday git work, code review, and Unity/C# development.

## What's inside

```
.claude-plugin/marketplace.json   # makes this repo a plugin marketplace
plugins/
  core/                           # project-agnostic
    skills/
      commit-message/             # Conventional Commits from staged diff
      code-review/                # prioritized, verified review of a diff/PR
      pr-description/             # PR title + body from branch changes
      git-workflow/               # branches, rebase/merge, conflicts, undo
  unity/                          # Unity / C#
    skills/
      unity-csharp/               # script conventions, serialization, lifecycle
      unity-performance/          # profiling, GC, rendering, UI, physics
      unity-assets-and-scenes/    # .meta, scenes/prefabs, VCS, merge conflicts
      unity-editor-tools/         # inspectors, windows, postprocessors, Undo
rules/
  CLAUDE.md                       # general working rules
  unity/CLAUDE.md                 # Unity project rules template
scripts/install.sh                # manual install without the marketplace
```

## Install

### Option 1 — as a plugin marketplace (recommended)

Inside Claude Code:

```
/plugin marketplace add KaterinaZv/claude-skills
/plugin install core@claude-skills
/plugin install unity@claude-skills
```

Update later with `/plugin marketplace update claude-skills`.

### Option 2 — copy skills manually

```bash
git clone https://github.com/KaterinaZv/claude-skills.git
cd claude-skills
./scripts/install.sh                          # all skills, globally (~/.claude/skills)
./scripts/install.sh --plugin unity --project ~/Projects/MyGame   # one plugin into a project
./scripts/install.sh --link                   # symlinks, so `git pull` updates them
```

### Rules

- **Global:** `./scripts/install.sh --rules` copies `rules/CLAUDE.md` to `~/.claude/CLAUDE.md` (existing file is backed up).
- **Unity project:** copy `rules/unity/CLAUDE.md` into the project root as `CLAUDE.md` and fill in the *Project* section.

## Usage

Skills load automatically when the task matches their description — just ask:

- "commit this" → `commit-message`
- "review my changes" / "review PR #42" → `code-review`
- "write a PR description" → `pr-description`
- "I have merge conflicts in the scene" → `unity-assets-and-scenes` + `git-workflow`
- "the game stutters when opening inventory" → `unity-performance`
- "make a tool that renames all selected prefabs" → `unity-editor-tools`

You can also call one directly: `/core:code-review`.

## Writing a new skill

```
plugins/<plugin>/skills/<skill-name>/SKILL.md
```

```markdown
---
name: skill-name
description: What it does and WHEN to use it (this text decides when Claude picks the skill).
---

# Title

Instructions, checklists, examples. Keep it focused; put long references in extra files next to SKILL.md and link them.
```

Tips:
- The `description` is the trigger — mention the user phrases and situations it covers.
- Write concrete rules and checklists, not general advice the model already knows.
- Keep each skill to one job; split if it grows past ~200 lines.

## License

MIT
