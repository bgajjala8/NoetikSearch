---
name: correct
description: Turn an agent mistake into a permanent fix, so it never happens twice. Use when the user says an agent got something wrong, repeats a correction, or runs /correct.
---

# Correct a mistake for good

A mistake may happen once. The fix makes the second time impossible.

## Steps

1. Say the mistake in one sentence. Ask the user if you are not sure what it was.
2. Pick the **strongest** fix that works, from this list, top first:
   1. **Make it impossible:** change types, structure or the API so the wrong
      code can't be written.
   2. **Lint rule or CI check:** fails the build when it happens.
   3. **Test:** fails when the behavior is wrong.
   4. **Hook:** a Claude Code hook in `settings.json` that blocks or checks it.
   5. **AGENTS.md line:** only when none of the above can catch it.
3. Tell the user which layer you picked and why, in two lines. Wait for an OK.
4. Make the fix on its own branch: `fix/harness-<short-name>`.
5. Prove it: show the check failing on the old mistake, then passing.
6. Commit with `fix(harness): <what it prevents>`, then add one line under
   `## Corrections` in the repo's `AGENTS.md`:
   `- <date>: <mistake> → <fix and where it lives>`.

## Rules

- Prefer code over words. A prompt can be ignored; a failing check can't.
- One mistake, one fix, one commit.
- If the fix belongs in every repo, put it in NoetikSearch instead and say so.
