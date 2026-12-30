---
name: rfc
description: Write or revise an RFC (HashiCorp style) as a Markdown PR in the project repo, get it checked by the rfc-builder and rfc-critic agents and reviewed by Chitti, then answer the user's review comments. Use when the user wants to design something new, asks for an RFC, or comments on an open RFC PR.
---

# Write an RFC as a PR

The user has ADHD and dyslexia. The RFC must be easy to scan: short
sentences, tables and diagrams over paragraphs, the point first.

## 1. Set up

1. Find the repo. A product → its own repo. The user's workflow or
   factory → `~/code/noetik`.
2. Pick the number: the next free `docs/rfc-NNN/` (001, 002, ...). Another project in
   this repo may have taken one, so check open RFC PRs and `origin/rfc/*` branches too.
3. Branch from `main`: `rfc/NNN-<short-name>`.
4. Ask at most one question at a time, and only what you can't find out.

## 2. Research

- Read the code and docs the RFC touches.
- Look up outside facts on real pages. Keep every link you use.
- Never invent numbers, quotes or tools. Unknown → an open question.

## 3. Write `docs/rfc-NNN/README.md`

```
# RFC-NNN: <title>

Status: Draft · Author: <user> · <date>

## Summary        one paragraph, the decision first
## Problem        what hurts today, with evidence
## Goals          measurable bullets
## Non-goals      what this will not do
## Design         Mermaid diagram + short sections
## Alternatives   table: option · good · bad · verdict
## Rollout        full tickets, T1, T2, ... (see "Write the tickets")
## Open questions - [ ] checklist
## Sources        every link used
```

Writing rules:

- First sentence of each section is its point.
- Sentences under 25 words. Paragraphs at most 3 sentences.
- Compare things in a table. Show flows, architecture and timelines as
  Mermaid (`flowchart`, `sequenceDiagram`, `gantt`).
- Every ticket has a "Done when" with a command someone can run.

### Write the tickets

The designer writes the full tickets, in every RFC, and keeps them in step with
the design as it changes. Approving the RFC approves the tickets.

First read the rules of whoever gets the work next: `/split-rfc`,
`~/.claude/agents/chitti.md` and "Project flow" in `CLAUDE.md`. The tickets have
to fit how they work.

1. Order them by dependency: database → API → validation → load tests.
2. Cut each piece until one PR stays small: about 400 changed lines or less,
   readable in 10 minutes. It must be testable on its own.
3. Write each one like this:

```
### T<n> <short name>
**What you get:** one or two plain sentences for the user.
**Check it yourself:** 1 to 3 steps the user can do in 5 minutes, and what they should see.

For the agent:
- **Why:** one sentence, linked to the RFC section.
- **Needs:** the tickets it depends on, or "none".
- **Read first:** exact file paths, and the RFC sections it needs.
- **Done when:** a test someone can run, with the exact command.
- **Proof:** what the PR must show (test output, screenshot, curl output).
- **Branch:** `t<n>-<short-name>`
```

The first two lines are for the user, who has ADHD and dyslexia, and wants to review
the work, not only trust it. Say what they can do or see when the ticket is done. No
file paths, no jargon and no commands, except ones they will type themselves.
Nothing they can try? Say what to look at instead. If those lines alone don't show
why the ticket exists and how to see that it works, rewrite them.

Ticket agents never see our chat. If a ticket needs something that was only said
there, put it in a file. If that file doesn't exist yet, the RFC says which step
creates it, and who does it.

## 4. Get it checked

1. Run two agents on the file at the same time:
   - `rfc-builder` tries to build from it, and lists what it had to guess.
   - `rfc-critic` attacks the design.
   Give them the path and nothing else. Explaining the RFC hides its gaps.
2. Fix every guess that matters, and every critic finding you agree with. For
   any finding you reject, add a line to Open questions.
3. Repeat with a **new** `rfc-builder` each round, because one that has seen the
   RFC stops noticing its gaps. Stop when it has 0 guesses that matter and the
   critic says PASS.

### Then Chitti reviews it

When both are clean, Chitti checks that it can really be built (`/review-rfc`).
Use the Chitti in the next tab, so the user can watch and talk to her there. She is
your partner: never use a Chitti from another workspace.

1. Find her name. `ListAgents` shows topics, not "chitti", but herdr labels her pane:
   ```
   herdr pane list | jq -r --arg ws "$HERDR_WORKSPACE_ID" '.result.panes[]
     | select(.workspace_id == $ws and .label == "chitti") | .terminal_title_stripped'
   ```
2. **One name, and `ListAgents` lists it:** send her the absolute path with
   `SendMessage`, ask for `/review-rfc`, and set `notify_when_idle: true`.
   **Otherwise, or if the message is held or she goes idle without answering:**
   don't guess. Run the
   `chitti` agent as a subagent: "Review only. Skip the board. Follow
   `~/.claude/skills/review-rfc/SKILL.md` on <path>." Later rounds go to that
   same subagent. Tell the user you did this.
3. Fix each finding, or tell her why not. At most 3 rounds, until she says READY.
4. If her fixes changed the design or the tickets, run a new `rfc-builder` and
   the critic once more. Go back to her only if that changes what she reviewed.
5. Still disagree after 3 rounds? Ask the user one plain question, with both
   views in a line each.

Her READY is not the user's approval. Never pass it on as one.

### Before you ask the user

If a guess needs the user's decision, ask that one question.
**Don't ask for approval before both checks are clean and Chitti says READY.**
Otherwise the user becomes the checker. If they offer it early, say what is still open.

## 5. Open the PR

1. Commit: `docs(rfc): RFC-NNN <title>`.
2. Push and open a PR into `main`, titled `RFC-NNN: <title>`, with labels
   `rfc` and `needs-you` (create the labels if missing).
3. PR body: the Summary, the open questions, then `Reviewed by Chitti: <commit>`.
   Update that line after each new review, so `/split-rfc` knows what she saw.
4. Reply to the user with the PR link, one line on what the checks found (for
   example "Builder: 0 guesses that matter. Critic: PASS. Chitti: READY after 2
   rounds."), and how to read it: on GitHub, or with `ctrl+b d` in herdr. If they
   have the old version open, they press `q` first.

## 6. Review comments

When the user comments on the PR, or tells you in chat:

1. Read line comments:
   `gh api repos/<owner>/<repo>/pulls/<n>/comments`
2. Make each change. One commit per round: `docs(rfc): address review`.
3. Reply in each thread with what changed, in one or two lines:
   `gh api repos/<owner>/<repo>/pulls/<n>/comments/<id>/replies -f body='...'`
4. If the design or the tickets changed, update both to match, then run
   section 4, "Get it checked", again.
5. If the user caught something the checks missed, improve "Always ask" in
   `claude/agents/rfc-builder.md`, by PR in noetik. Sharpen a question that
   should have caught it. Add a new one only if none fits, and never go past 7:
   merge or drop one first.

## 7. Approval

- Only the user merges the RFC PR. Merging means approved. **No agent ever merges
  one:** agents use the user's GitHub account, so nobody could tell the difference.
- Before the merge, change `Status: Draft` to `Status: Approved` if the
  user says it's approved.
- The user approves once, with you: they merge the PR, or say "approved" and you ask
  them to merge it. An RFC with no PR of its own, or one in `brain` (where merged only
  means saved), is approved when they tell you so. Then set its Status to Approved.
- Then tell your partner Chitti to start, with `SendMessage`: the RFC's path, its
  commit, and what the user approved. Check the merge with `gh pr view` first.
  Don't send the user to her tab. You watch the PR, she doesn't.
- She starts by herself with `/split-rfc`: a short check of what changed since her
  review, then issues and agents. If she can't start, fix what she says is missing.
