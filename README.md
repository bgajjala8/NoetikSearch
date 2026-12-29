# NoetikSearch

My AI software factory: the rules, skills and agents Claude Code uses on every project.

## Install

```
./install.sh
```

It links these files into `~/.claude`, so editing a file here changes it everywhere.
Anything already in `~/.claude` is backed up first, with a `.bak` name.

## What's here

```
claude/
  CLAUDE.md          my rules for every project
  skills/
    split-rfc/       /split-rfc: approved RFC → small GitHub issues
    correct/         /correct: an agent mistake → a test, lint rule or AGENTS.md line
    inbox/           /inbox: only what needs me, nothing else
  agents/
    reviewer.md      attacks a ticket branch before it becomes a PR
templates/
  AGENTS.md          starter agent file for each new repo
  pull_request_template.md   proof first, code second
install.sh           links claude/ into ~/.claude
```

## The flow

1. Write an RFC in Claude Docs. Approve it.
2. `/split-rfc` turns it into small issues, in order.
3. One agent per issue, one worktree each.
4. `reviewer` attacks each branch before its PR opens.
5. `/inbox` shows what needs me. Notifications stay off.
6. When an agent gets something wrong, `/correct` makes sure it never happens again.

## New repo

Copy the two templates in:

```
cp templates/AGENTS.md <repo>/AGENTS.md
mkdir -p <repo>/.github && cp templates/pull_request_template.md <repo>/.github/
echo '@AGENTS.md' > <repo>/CLAUDE.md
```

Then fill in the blanks in `AGENTS.md`.
