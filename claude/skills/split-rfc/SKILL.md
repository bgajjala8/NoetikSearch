---
name: split-rfc
description: Turn an approved RFC into small GitHub issues in dependency order, each with a "Done when" test. Use when the user says an RFC is approved, or asks to break an RFC into tickets.
---

# Split an RFC into tickets

Input: an RFC link (Claude Docs) or a path like `docs/rfc-001/README.md`, and the repo.

## Steps

1. Read the whole RFC. Stop and ask if it is not marked approved.
2. List the work in this order: database → API → validation → load tests.
3. Cut each piece until one PR stays small: about 400 changed lines or less,
   readable in 10 minutes.
4. For each ticket write:
   - **Title:** `T<n> <short name>`, for example `T3 create-link API`.
   - **Why:** one sentence, linked to the RFC section.
   - **Needs:** the tickets it depends on, or "none".
   - **Done when:** a test someone can run, with the exact command.
   - **Proof:** what the PR must show (test output, screenshot, curl output).
   - **Branch:** `t<n>-<short-name>`.
5. Show the ticket list to the user as one numbered list. Wait for an OK.
6. After the OK:
   - Create the long-lived branch `project/<name>` from `main` if it is missing.
   - Create each issue with `gh issue create`, in order, so numbers follow
     dependencies.
   - Add the label `needs-you` to none of them. That label is only for things
     waiting on the user.
7. Reply with the issue links, one per line, and which tickets can start now.

## Rules

- No ticket without a "Done when" test.
- A ticket that can't be tested alone is too big or cut wrong. Recut it.
- Don't invent scope. Everything traces back to a line in the RFC.
