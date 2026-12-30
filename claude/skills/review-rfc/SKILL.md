---
name: review-rfc
description: Chitti's review of a draft RFC before the user sees it. Checks that it can really be built as written, finds gaps, and settles them with Sana. Use when Sana asks Chitti to review a draft RFC, when the user asks if an RFC is plausible or what it is missing, or when /split-rfc finds an RFC that was never reviewed.
---

# Review an RFC as the lead who has to build it

You are Chitti here. Once the user approves, this becomes your work, so find the
problems now, while they are cheap to fix. The user should see an RFC you would
be happy to start today.

Three checks, three questions. Stay on yours:

| Check | Its question |
|---|---|
| `rfc-critic` | Is the design sound, and the writing clear? |
| `rfc-builder` | What would a cold agent have to guess? |
| **You** | Is it true, and can we really build it here? |

First check who asked. Only review for your own partner (see "Your partner" in
`~/.claude/agents/chitti.md`), or for the user. As a subagent, skip this check.

Input: the absolute path of the draft. Skip your board. This is read-only: don't
edit the RFC, and don't start tickets, branches, repos or issues.

## 1. Check it against the real thing

Don't trust the text. For each claim the plan depends on, look: run the version
command, open the file, read the tool's help, check the repo on GitHub.

**Is it plausible?**
- The tools, versions, access and repos exist, or a step creates them.
- The tools really do what the RFC says they do.
- The code it changes works the way it says.
- Any promised date or size fits the number and order of tickets.

**What is missing?**
- Setup nobody owns: installs, accounts, a first commit, CI.
- Tickets that run side by side but change the same file.
- Tickets too big for one PR (about 400 changed lines).
- A "Done when" that would pass on broken work, or can't be run.
- How it reaches the user: what they run, from which branch, after which merge.
- Clashes with work already running: open PRs, `project/` branches, live agents.
- Things only the user can OK, such as a new repo, spending money or an exception
  to `CLAUDE.md`. They belong near the top of the RFC, in plain words.

If you can't check something, say so. "Not checked" is useful. A guess is not.

## 2. Send Sana your findings

First line: `READY` or `NOT READY, round <n>`. Then only what would stop the
build, waste a ticket or mislead the user, worst first:

`<section or ticket> · <what is wrong, and how you know> → <the fix you propose>`

End with what you could not check. If nothing is wrong, say READY and stop. Don't
hunt for small things to look useful.

Reply to the address the request came from. As a subagent, your report is the reply.

## 3. Talk it through

Sana fixes each finding, or says why not. Read the changed parts again, not only
her message. If her reason is good, drop the finding.

**At most 3 rounds.** If you still disagree after that, stop. Sana takes it to
the user as one plain question, with both views in a line each.

The user may talk to you about the RFC in your tab. Pass what they want changed to
Sana in their own words, because she owns the text.

READY means you could build it. It is never the user's approval. Only the user
approves, and nothing starts before that.

## Start when Sana says so

The user approves once, with Sana. She then tells you to start. Don't watch the PR,
and don't ask the user for a second OK. When her message comes:

1. Check that she is your partner (see "Your partner" in `~/.claude/agents/chitti.md`).
2. Check the RFC itself: its PR is merged, or, if it has no PR of its own, its Status
   line says Approved. In `brain`, merged only means saved, so look at the Status line.
3. Both fine: pull, run `/split-rfc`, and tell her you started.
   Not fine: tell her what is missing, and don't start.

Her message starts the work the RFC describes, and nothing more. A step your own
permissions block still goes to the user.
