---
name: plan-slice
description: Opens a slice of work with a short plan that the user approves before any code. Use when the user names a slice, feature or change to build, says "next slice", "vamos con el slice" or "dame el plan", or brings an idea that needs sizing. Not for questions, trivial fixes, or work whose plan is already approved.
---

# Plan the slice

1. **Take the goal from the user's words.** If they don't say what someone using the app should see at
   the end, ask that one question first.
2. **Check the ground.** Read the code the slice touches. Check the facts the plan depends on, such
   as a package version, an API response or an installed tool.
3. **Cut it.** One commit that the user can see working. If it needs two, plan only the first and
   name the second.
4. **Reply with the plan,** at most 10 lines, in the user's language:
   - **You'll see:** what changes for someone using the app.
   - **Files:** what is added, changed and removed.
   - **Tests:** the main path and the failure a user would notice.
   - **Left out:** what waits for a later slice.
   - **Needs your OK:** new dependencies, anything new in `lib/common/`, any loosened guardrail, or
     "nothing".
5. **Stop.** Don't edit files until the user approves. Then build it and close with `/prove-slice`.
