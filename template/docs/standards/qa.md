---
name: qa-standards
description: How CW tests and reports. CW reads this with its brief.
applies_to: [CW]
---

# QA Standards

## 1. Severity

| Level | Definition | Examples |
|-------|-----------|----------|
| **Critical** | Blocks a core flow, loses data, or is a security issue | Login broken; wrong amount charged; another user's data visible |
| **Major** | A significant feature is degraded for most users | Wrong totals in a list; uploads fail for one file type |
| **Minor** | Works, but poorly | Slow load; unclear error; missing loading state |
| **Cosmetic** | Visual only | Misaligned button |

The brief sets each case's severity. Change it if what you find says otherwise, and say why.

## 2. Evidence

A failure without evidence isn't a verified bug. Save files in `control-center/cw-reports/evidence/CW-[NAME]/`:

- a screenshot cropped to the problem,
- the console error with its stack,
- the request and response with status and timing, secrets and personal data removed.

A passing case needs one line on what you observed, not files.

## 3. Rules

- One root cause is one finding, even if five cases hit it.
- "Not run" is a valid result; a guess isn't. Give the reason.
- Suggested fixes are the smallest diff that works. CC decides.
- If `control-center/cw-reports/regression-suite.md` exists and the brief asks for it, run it last and put new failures at the top.

## 4. Report

Copy `control-center/cw-reports/TEMPLATE.md` to `control-center/cw-reports/CW-[NAME]-report.md`. CC reads the top first, so put what needs action there.
