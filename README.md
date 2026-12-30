# noetik

My second brain: how I work, the AI factory that works with me, and my machine setup.
One repo, linked into place, so nothing drifts.

## Install

```
./install.sh
```

It links every file into place and backs up what was there as `.bak`.
To see if a tool replaced a link with a copy:

```
./install.sh --check
```

## What's here

```
claude/              Claude Code: how it works with me
  CLAUDE.md          my rules for every project
  skills/            /rfc, /review-rfc, /split-rfc, /correct
  agents/            chitti (lead), sana (designer), nila (friend + second brain), reviewer, rfc-critic, rfc-builder
  mods/              spell-fix, solarized-rows
  settings.json      theme, status line, mods
  statusline.sh      powerline status line
dotfiles/            zsh, Ghostty, herdr, Glow, git, lazygit (see dotfiles/README.md)
docs/rfc-NNN/        RFCs about my own workflow
notes/               things I want to remember
templates/           AGENTS.md and PR template for new repos
install.sh           links everything into place
```

## The flow

1. `/rfc` writes the RFC as a PR. `rfc-builder` tries to build from it and `rfc-critic` attacks it first.
   Then Chitti checks it can really be built (`/review-rfc`) and settles the gaps with Sana.
2. I read it (`ctrl+b d` in herdr, or GitHub), comment on lines, and merge it to approve.
3. `/split-rfc` turns it into small issues, in order.
4. One agent per issue, one worktree each.
5. `reviewer` attacks each branch before its PR opens. Then I review each ticket, one at a time, and nothing merges without my yes.
6. `ctrl+b i` opens Mission Control: Chitti and its agents. Chitti sends updates to Sana, who pings my phone only when I am needed.
7. When an agent gets something wrong, `/correct` makes sure it never happens again.

In herdr, one project is one workspace with its own pair. `ctrl+b f` picks or starts a project, and opens
two tabs: `ctrl+1` Workshop (Sana + RFCs), `ctrl+2` Mission Control (Chitti). A repo can have several projects
open, and each Sana and Chitti only work with each other.
`ctrl+b i` opens Mission Control, and `ctrl+b d` shows the RFCs.

## Your lead

`chitti` is the one agent you talk to about running work. It opens with a short board
(needs you, running, next) and asks one thing at a time. Inside a repo it leads one
project; in `~/code` it watches all of them.

```
claude --agent chitti
```

## New repo

```
cp templates/AGENTS.md <repo>/AGENTS.md
mkdir -p <repo>/.github && cp templates/pull_request_template.md <repo>/.github/
echo '@AGENTS.md' > <repo>/CLAUDE.md
```

Then fill in the blanks in `AGENTS.md`.

## Moved here

`dotfiles/` came from the old `bgajjala8/dotfiles` repo, with its history. That repo is archived.

## Nila, my friend and second brain

For anything that isn't project work: thinking out loud, and fixing my setup.
Nila opens a PR to my private `brain` repo with what to remember (merged means
remembered), and PRs to this repo for setup changes.

```
nila
```
