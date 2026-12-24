---
name: cw-report-triage
description: Process a CW QA report. Use when the cw-reviewer subagent finishes or a new file appears in control-center/cw-reports/.
---

# cw-report-triage

1. Start from CW's summary. Read the full detail only for cases that failed or were partial.
2. Reproduce each critical and major finding before fixing it.
3. Act by severity:

| Severity | Do |
|----------|----|
| Critical | Stop and fix now. A data leak or auth bypass: tell Sir immediately |
| Major | Fix this session, unless Sir defers it |
| Minor, cosmetic | Add to `roadmap.md` and batch |

4. Frontend bugs: fix them. Backend bugs: put them all in one LV prompt. Suggested fixes are advice; check them against the code first.
5. Answer CW's questions under `## Answers from CC` in the report.
6. CW edited production code? Revert it and log it.
7. Re-run only the failed cases. Add each fixed bug to `control-center/cw-reports/regression-suite.md`.
8. Move the closed report to `control-center/cw-reports/archive/` and note the result in `build-state.md`.
