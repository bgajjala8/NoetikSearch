# AGENTS.md

Rules for AI agents working in this repo.

## What this repo is

The user's second brain: global Claude Code rules, skills, agents and mods, their
machine config (dotfiles), workflow RFCs, notes and repo templates. No app code.
Every file here is live: `install.sh` links it into place on the user's Mac.

## Layout

```
claude/CLAUDE.md          global rules, linked to ~/.claude/CLAUDE.md
claude/skills/<name>/     one skill per folder, SKILL.md inside
claude/agents/<name>.md   one subagent per file
claude/mods/<name>/       Claude Code mods, loaded via settings.json
claude/settings.json      linked to ~/.claude/settings.json
dotfiles/                 zsh, Ghostty, herdr, Glow, git, lazygit
docs/rfc-NNN/README.md    workflow RFCs
notes/                    the user's notes
templates/                files copied into each new repo
install.sh                links everything into place
```

## Rules

- The user has ADHD and dyslexia. Write short lines, plain words, numbered steps.
- Skills need frontmatter with `name` (same as the folder) and `description`
  (what it does + when to use it).
- Agents need frontmatter with `name`, `description` and `tools`. Exception: an
  agent run as the main session (`chitti`, `sana`, `nila`, `ticket`) leaves `tools` out, so it keeps them all.
- A new skill, agent, mod or config file goes in the README's "What's here" list
  and, if it lives outside the repo, in `install.sh`.
- Keep `install.sh` POSIX `sh`, and safe to run twice.
- Never commit secrets. Anything private gets a `.local` or `.private` name.
- Files are linked live: switching branches in the main checkout changes the
  user's real config. Use a git worktree for any branch work.

## Before you finish

```
sh -n install.sh
./install.sh --dry
./install.sh --check
```

The first two must run without errors. `--check` must say "All linked." on the
user's Mac.
