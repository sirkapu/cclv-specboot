---
name: lv-review
description: Review what Lovable shipped before wiring the frontend. Use after an LV turn completes, or after a pull that brings in Lovable commits.
---

# lv-review

## 1. Pull and audit

`bash scripts/start.sh` pulls and runs the audit. If you already pulled by hand, run `bash scripts/verify-after-pull.sh`. The audit checks every file Lovable touched against `OWNERSHIP.md`, then runs lint and build.

## 2. Read the change locally

The local clone is cheaper and more complete than MCP diffs:

```bash
git diff --stat <before>..<after>
git diff <before>..<after> -- <the files that matter>
```

Read migrations and endpoints in full; skip generated files (`types.ts`, lockfiles, `ui/`). Compare with LV's reply: a file changed but not mentioned, or the reverse, is a yellow flag. Use `get_diff` only when you can't pull; start with `files_only: true`, then pass `path`.

## 3. Decide

| Found | Do |
|-------|----|
| New table | It must have grants, RLS enabled, and policies in the same migration |
| Lane crossing | A real fix: keep the behavior, make the code yours. Scope creep: restore the file. Log either in `build-state.md` (base.md §11) |
| Contract shape changed | Update `src/contracts/` first (or push back), then fix the hooks |
| Secret missing | Tell Sir what to set and where (base.md §12) |
| Lint or build fails in LV's file | Send LV a fix prompt. In a CC file: fix it |
| Endpoint fails in the smoke test | Read the logs (Lovable editor, or Supabase dashboard on your own Supabase). Usually a secret or RLS |
| Work landed on a `lovable-sync` branch | You pushed while LV was editing. Audit that branch, then merge it |
| The audit missed a Lovable commit | Check `git log --format='%an %ae'` and set `LOVABLE_AUTHOR_REGEX` |

Put several problems in **one** fix prompt.

## 4. Smoke-test, then wire

Run the flow that hits the new endpoint yourself: status code, response shape, no console errors. "Tests passed" in LV's reply isn't evidence. Then build the frontend against the contract.

## 5. Record

Add an "Outcome" line to `control-center/lv-prompts/LV-[NAME].md`: date, commit range, crossings, contract changes, open issues. That replaces a separate response report. Use `lv-responses/` only in paste mode, where LV writes the file. With Spec Kit, tick the LV task IDs in `tasks.md`.
