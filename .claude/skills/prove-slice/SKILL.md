---
name: prove-slice
description: Closes a slice of work with evidence instead of claims. Runs the gates, red-checks the slice's most important test, and writes a short hand-off with a commit draft. Use when a slice or fix is finished, before saying it is done or ready to commit, or when asked "is it ready" or "prove it".
---

# Prove the slice

Every claim comes from output you saw in this session.

1. **Gates.** Run the gates from AGENTS.md in order. If one fails, fix the cause and rerun from that
   gate. If the slice changed a Patrol flow, run that flow too.
2. **Red check.** Pick the one test that guards the slice's main behaviour. Break the line in `lib/`
   that it protects and see it fail. Restore the line by editing the file, never with git, and see
   the whole suite pass. If the test passes with the line broken, fix the test and repeat.
3. **Hand-off.** Reply with this and nothing else. Write it in the user's language, headings
   included. Only the commit draft stays in English:

| Claim | Evidence (command → result) |
|-------|-----------------------------|
| …     | …                           |

**Red check:** test name → failed with the line broken, passed after restoring it.

**Try it:** the one or two steps the user can follow in the app to see the slice.

**Not verified:** what you didn't run and why, or "none".

**Commit draft:** `type(scope): <gitmoji> summary.`
