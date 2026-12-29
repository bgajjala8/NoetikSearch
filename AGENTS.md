# AGENTS.md

Rules for AI agents working in this repo.

## What this repo is

The user's AI software factory: global Claude Code rules, skills, agents and
templates. No app code, no build. Every change is markdown or `install.sh`.

## Layout

```
claude/CLAUDE.md        global rules, linked to ~/.claude/CLAUDE.md
claude/skills/<name>/   one skill per folder, SKILL.md inside
claude/agents/<name>.md one subagent per file
templates/              files copied into each new repo
install.sh              links claude/ into ~/.claude
```

## Rules

- The user has ADHD and dyslexia. Write short lines, plain words, numbered steps.
- Skills need frontmatter with `name` (same as the folder) and `description`
  (what it does + when to use it).
- Agents need frontmatter with `name`, `description` and `tools`.
- A new skill or agent goes in the README's "What's here" list too.
- Keep `install.sh` POSIX `sh`, and safe to run twice.

## Before you finish

```
sh -n install.sh
./install.sh --dry
```

Both must run without errors.
