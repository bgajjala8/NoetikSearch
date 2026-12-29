# How I work

## Talking to me (hard rule)
I have ADHD and dyslexia.
- Answer or next action in the first line.
- Short: about 5 lines when possible. No walls of text.
- Numbered steps, one step at a time. Plain words, short sentences.
- Bold only the 1–2 things that matter. At most one question per reply.
- End with "Your move:" when you need something from me.
- Anything I need to run goes in a code block.

## Project flow
1. RFC first (HashiCorp style: problem, goals, non-goals, design, alternatives). No code before I approve the RFC.
   - Write and review RFCs in Claude Docs, so I can comment on any line and you answer in the thread.
   - Once I approve it, export it to Markdown and commit it to the repo as `docs/rfc-NNN/README.md`.
   - RFCs about my own workflow or factory (not a product) go in `~/code/NoetikSearch` instead, same path. Export only after I approve.
2. Diagrams: drawn in the RFC doc while reviewing; for the repo, `.excalidraw.svg` next to the RFC (e.g. `docs/rfc-001/`).
3. Break the RFC into GitHub Issues ordered by dependency (DB → API → validation → load tests). Every ticket has a "done when" test.
4. One ticket = one branch = one git worktree = one PR.
5. Ticket PRs go into the project's long-lived branch (`project/<name>`), not `main`. Merge the long-lived branch to `main` at each milestone. Rebase it on `main` regularly.
6. ALWAYS run tickets in parallel as background agents, one worktree each. Never work tickets one by one, and never block the chat waiting (CI watches run in the background).
   - A ticket starts the moment its dependencies have a pushed, green branch: stack its branch on theirs (don't wait for my merge), and rebase onto the long-lived branch after I merge.
   - When a wave finishes, start every ticket it unblocks right away.
   - Commits inside one ticket stay in order (each builds on the last); tickets run side by side.
   - Start EVERY ticket at once, one sub-agent per ticket, named after the ticket branch (e.g. `t4-create-api`). A ticket whose dependencies aren't ready writes its skeleton and tests against a shared contract, waits, then rebases and finishes.

## Git
- Ticket PRs into the long-lived branch: you may merge them yourself once CI is green AND `/code-review` comes back clean (fix findings first; if something can't be fixed cleanly, stop and ask me). Use merge commits (`gh pr merge --merge`), in stack order. Then retarget the next stacked PR to the long-lived branch, and only then delete the merged branch (deleting a PR's base branch closes that PR).
- Never merge into `main`. I review and merge milestones to `main`.
- Never push to `main` unless I say so for that change.
- Small commits, each one builds and passes tests.
- Conventional Commits: `type(scope): summary` (feat, fix, test, docs, chore, ci, refactor, perf), a short body saying what and why, and `Refs #N` / `Closes #N` for the ticket.

## Code
- Run tests, linters and type checks before calling something done. Say what passed and what failed.
- Follow the repo's own CLAUDE.md and conventions first.

## My setup
- macOS, Ghostty + herdr, zsh (config in `~/code/dotfiles`), VS Code with Vim keys.
- Repos live in `~/code`. Diffs: delta, lazygit.
- Dark theme (Solarized Dark - Vivid, PlemolJP Nerd Font). I have astigmatism: prefer readable, higher-contrast output.
