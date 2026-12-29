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
    rfc/             /rfc: write an RFC as a Markdown PR, then answer review comments
    split-rfc/       /split-rfc: approved RFC → small GitHub issues
    correct/         /correct: an agent mistake → a test, lint rule or AGENTS.md line
    inbox/           /inbox: only what needs me, nothing else
  agents/
    reviewer.md      attacks a ticket branch before it becomes a PR
    rfc-critic.md    attacks a draft RFC before I see it
templates/
  AGENTS.md          starter agent file for each new repo
  pull_request_template.md   proof first, code second
install.sh           links claude/ into ~/.claude
```

## The flow

1. `/rfc` writes the RFC as a PR. `rfc-critic` attacks it first.
2. I read it (`glow` or GitHub), comment on lines, and merge it to approve.
3. `/split-rfc` turns it into small issues, in order.
4. One agent per issue, one worktree each.
5. `reviewer` attacks each branch before its PR opens.
6. `/inbox` shows what needs me. Notifications stay off.
7. When an agent gets something wrong, `/correct` makes sure it never happens again.

## New repo

Copy the two templates in:

```
cp templates/AGENTS.md <repo>/AGENTS.md
mkdir -p <repo>/.github && cp templates/pull_request_template.md <repo>/.github/
echo '@AGENTS.md' > <repo>/CLAUDE.md
```

Then fill in the blanks in `AGENTS.md`.
