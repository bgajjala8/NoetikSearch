---
name: inbox
description: Show only the things waiting on the user, across their GitHub repos, as a short numbered list. Use when the user asks what needs them, what's next, or runs /inbox.
---

# Inbox: only what needs me

The user reads this instead of notifications. Keep it short and scannable.

## Gather

Run these, quietly:

```
gh search prs --author=@me --state=open --json repository,number,title,url
gh search prs --review-requested=@me --state=open --json repository,number,title,url
gh search issues --label=needs-you --state=open --owner=@me --json repository,number,title,url
```

For each open PR, check CI with `gh pr checks <number> --repo <repo>`.

## Sort into three groups

1. **Needs you:** ready for review (CI green and review clean), a question for
   the user, or the `needs-you` label.
2. **Broken:** CI failing or merge conflicts. Say if an agent is already on it.
3. **Running:** everything else. Count only, no list.

## Output

- At most 10 lines in all.
- One line per item: `<repo>#<n> <title> → <the one action>`.
- Proof first: for a PR ready to review, link its proof (test output or
  screenshot), not the diff.
- Nothing needs the user → say "Inbox empty" and stop.
