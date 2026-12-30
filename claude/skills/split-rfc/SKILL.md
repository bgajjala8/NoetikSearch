---
name: split-rfc
description: Check what changed in an approved RFC since Chitti's review, create its tickets as GitHub issues in dependency order, and start the work. Use when the user says an RFC is approved, says "go" on one, or asks to break an RFC into tickets.
---

# Turn an RFC's tickets into issues, and start

The designer already wrote the tickets (T1, T2, ...) in the RFC, and the user
approved them with it. Don't write them again, and don't ask for a second OK.

Input: an RFC link (Claude Docs) or a path like `docs/rfc-001/README.md`, and the repo.

## Steps

1. Read the whole RFC. Stop and ask if it is not marked approved.
2. Do a short check. The RFC PR says `Reviewed by Chitti: <commit>`. Look only at:
   - **What changed since:** `git diff <commit> -- docs/rfc-NNN/`. The Status line
     changing to Approved is expected.
   - **What is running now** that would clash: open PRs and `project/` branches.
   - Every "Read first" file still exists, or a step before the ticket creates it.

   No such line? It was never reviewed, so run the checks in `/review-rfc` on it
   yourself first. Then use step 3 on what you find.

   Any ticket that changed must still pass these:
   - It has What you get, Check it yourself, Why, Needs, Read first, Done when, Proof and Branch.
   - "Done when" is a test someone can run, with the exact command.
   - One PR stays small: about 400 changed lines or less.
   - The order is right, and no ticket needs one that comes later.
   - It traces back to a line in the RFC.
3. Decide:
   - **All good:** go on. Don't wait.
   - **Small fix** (typo, missing branch name, clearer command): fix it in the
     issue, and say so in the reply.
   - **Real change** (add, drop, split or merge a ticket, or change its scope or
     what "Done when" proves): stop that ticket. Ask the user about only
     that change, through Sana, and wait for an OK.
   - **A "Read first" file is missing and no step creates it:** hold that ticket,
     start the others, and tell the user which file.
   - **No full tickets in the RFC** (an older one): write them in the format from
     `/rfc`, show one numbered list, and wait for an OK.
4. Create the long-lived branch `project/<name>` from `main` if it is missing. If it
   exists but has no work yet, bring it up to date with `git merge --ff-only origin/main`.
5. Create each issue with `gh issue create`, in order, so numbers follow
   dependencies. Title: `T<n> <short name>`, for example `T3 create-link API`.
   Keep "What you get" and "Check it yourself" at the top of the issue. The user
   reads those.
   Add the label `project:<name>` to each (create it if missing), so projects in the
   same repo don't mix. If a ticket's branch name is already taken, put the project
   name in front of it.
   Add the label `needs-you` to none of them. That label is only for things
   waiting on the user.
6. Start the ticket agents, as the "Project flow" rules in `CLAUDE.md` say.
7. Tell Sana what is running now, with the link to the issue list. She tells the user.

## Rules

- No ticket without a "Done when" test.
- A ticket that can't be tested alone is too big or cut wrong. That is a real
  change, so ask.
- Don't invent scope. Everything traces back to a line in the RFC.
