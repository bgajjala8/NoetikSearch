---
name: rfc
description: Write or revise an RFC (HashiCorp style) as a Markdown PR in the project repo, get it attacked by the rfc-critic agent, then answer the user's review comments. Use when the user wants to design something new, asks for an RFC, or comments on an open RFC PR.
---

# Write an RFC as a PR

The user has ADHD and dyslexia. The RFC must be easy to scan: short
sentences, tables and diagrams over paragraphs, the point first.

## 1. Set up

1. Find the repo. A product → its own repo. The user's workflow or
   factory → `~/code/noetik`.
2. Pick the number: the next free `docs/rfc-NNN/` (001, 002, ...).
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

1. Order them by dependency: database → API → validation → load tests.
2. Cut each piece until one PR stays small: about 400 changed lines or less,
   readable in 10 minutes. It must be testable on its own.
3. Write each one like this:

```
### T<n> <short name>
- **Why:** one sentence, linked to the RFC section.
- **Needs:** the tickets it depends on, or "none".
- **Done when:** a test someone can run, with the exact command.
- **Proof:** what the PR must show (test output, screenshot, curl output).
- **Branch:** `t<n>-<short-name>`
```

## 4. Get it attacked

Run the `rfc-critic` agent on the file. Fix every finding you agree with.
For any you reject, add a line to Open questions. Repeat until it says PASS.

## 5. Open the PR

1. Commit: `docs(rfc): RFC-NNN <title>`.
2. Push and open a PR into `main`, titled `RFC-NNN: <title>`, with labels
   `rfc` and `needs-you` (create the labels if missing).
3. PR body: the Summary, then the open questions.
4. Reply to the user with the PR link and how to read it:

```
glow -s dark -w 90 docs/rfc-NNN/README.md
```

## 6. Review comments

When the user comments on the PR, or tells you in chat:

1. Read line comments:
   `gh api repos/<owner>/<repo>/pulls/<n>/comments`
2. Make each change. One commit per round: `docs(rfc): address review`.
3. Reply in each thread with what changed, in one or two lines:
   `gh api repos/<owner>/<repo>/pulls/<n>/comments/<id>/replies -f body='...'`
4. If the design changed, update the tickets too, then run `rfc-critic` again.

## 7. Approval

- Only the user merges the RFC PR. Merging means approved.
- Before the merge, change `Status: Draft` to `Status: Approved` if the
  user says it's approved.
- After the merge, tell the user to say "go" to Chitti. She runs `/split-rfc`:
  one last review of the tickets, then issues and agents.
