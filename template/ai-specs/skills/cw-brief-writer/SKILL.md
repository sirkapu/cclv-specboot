---
name: cw-brief-writer
description: Write a QA brief and run the cw-reviewer subagent on it. Use after shipping a risky or user-facing flow (payments, auth, forms, data writes), or when asked to QA something.
---

# cw-brief-writer

A CW run costs a whole extra context. Use it for flows where a miss is expensive, for confirming a reported bug is fixed, or for regression after several slices. For copy, styling or a one-minute check, look at it yourself.

1. Finish the slice first; CW shouldn't test a moving target.
2. Copy `control-center/cw-briefs/TEMPLATE.md` to `CW-[NAME].md`. One brief, one flow, 3 to 8 cases.
3. Each golden path gets at least one unhappy path: empty or oversized input, a network failure, a signed-out or wrong user, a double click, two tabs.
4. Give each case a severity, and write everything CW needs into the brief (URL, start command, account, data). CW doesn't see this conversation or `CLAUDE.md`.
5. Run it: the `cw-reviewer` subagent with "Run CW on `control-center/cw-briefs/CW-[NAME].md`". If it must commit fixtures, use `isolation: worktree`.
6. Process the report with `cw-report-triage`.
