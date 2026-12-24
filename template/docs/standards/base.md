---
name: base-standards
description: Shared rules for CC, LV and CW. Open the section you need.
applies_to: [CC, LV, CW]
---

# Base Standards

Shared by every agent in this repo. Each agent's own instructions carry the essentials; open a section here when you need the detail.

§1 is adapted from [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) (MIT), derived from [Karpathy's observations on LLM coding failures](https://x.com/karpathy/status/2015883857489522876).

## 1. Engineering disciplines

### §1 — Think before coding

Think in proportion to the task's tier:
- Trivial — the standing rules below; no extended-thinking trigger.
- Standard — think before coding or writing.
- Major — ultrathink before coding.

These are task tiers, unrelated to the file sizes in §5. [Why tiered](https://github.com/sirkapu/cclv-specboot/blob/main/docs/decisions/2026-07-27-ubc-tier-ladder.md). In practice:

| Tier | CC | LV |
|------|----|----|
| Trivial, Standard | The session's default effort | Normal message |
| Major (new data model, auth, payments, a change across both lanes) | Sir raises effort: `/effort high`, or types `ultrathink` for one turn. Written in a file the word does nothing | CC sends a `plan_mode` message first |

State assumptions. If several readings exist, present them instead of picking silently. If a simpler way exists, say so. If something is unclear, stop and ask: CC asks Sir, LV asks in its reply, CW writes "Questions for CC".

### §2 — Simplicity first

The minimum code that solves the problem: no unrequested features, no abstractions for single-use code, no speculative configurability, no handling for impossible cases. If 200 lines could be 50, rewrite it.

### §3 — Surgical changes

Every changed line traces to the request. Match the existing style. Don't improve, reformat or refactor what isn't broken. Remove what your own change left unused; mention other dead code, don't delete it.

### §4 — Goal-driven execution

Turn the task into a check you can run, then loop until it passes: "fix the bug" becomes "reproduce it, fix it, confirm it no longer reproduces". What counts as verified:

- **CC:** lint, build, and the flow in a browser.
- **LV:** the migration applies, the endpoint returns the contract's shape, and access rules allow what they should and deny what they shouldn't.
- **CW:** every case in the brief has a result with evidence.

## 2. Sources of truth

| Source | Declares |
|--------|----------|
| `OWNERSHIP.md` | Who edits which files |
| `src/contracts/` | API shapes between CC and LV |
| This file | Shared conventions |

## 3. Language

Code, comments, commits, logs, tests and schema names are in English. UI strings use the project's `PRIMARY_LANGUAGE` (see `CLAUDE.md`).

## 4. Type safety

TypeScript strict, no `any`: use `unknown` with narrowing, or a discriminated union. Supabase types are generated in `src/integrations/supabase/types.ts` (LV regenerates them after schema changes).

## 5. File sizes

| Applies to | Ceiling |
|------------|---------|
| Services, utils, config, types | 200 lines |
| Components, page containers, hooks | 300 lines |
| Mock data, locale constants, pure type definitions | Exempt |

50 lines per function. Past a ceiling, split the file.

## 6. Naming

| Artifact | Convention |
|----------|-----------|
| Migrations | `YYYYMMDDHHMMSS_descriptive_snake_case.sql` (UTC) for Supabase; Drizzle's own names under `drizzle/migrations/` |
| Server functions (TanStack Start) | `camelCaseVerbNoun`, exported from `kebab-case.functions.ts` |
| Edge functions | `kebab-case-verb-noun` |
| Contract files | `kebab-case.ts`, matching the endpoint |
| Database tables | `snake_case_plural` |
| RLS policies | `<table>_<action>_<role>` |
| Components / hooks | `PascalCase.tsx` / `useCamelCase.ts` |
| Storage buckets | `kebab-case`, private by default |

## 7. Lane crossings

If you edit a file outside your lane, log it under **"Lane Crossings"** (LV in its reply, CC in `build-state.md`, CW in its report): which file, what changed, why it couldn't be done in-lane. A silent crossing is a regression.

## 8. Tests

If the project has a test framework, write the failing test first, then the minimum code. If it doesn't, define the behavior to check and exercise the flow.

## 9. Commits

One concern per commit, in conventional style: `feat(scope): summary` (`fix`, `refactor`, `chore`, `docs`, `test`, `perf`). Imperative, lowercase, under 72 characters. Use the body for the why when the diff doesn't show it. Never `--no-verify`. Docs that a change makes stale are updated with it.

## 10. Git flow with Lovable

- **`main` is the synced branch.** Lovable pushes to it shortly after each edit. The live site changes only when someone publishes in Lovable, and then everything on `main` goes live. So keep `main` releasable and put unfinished or risky work on a branch.
- **Pull** at session start and after every LV turn (`git pull --ff-only`, or `git pull --rebase` if you have unpushed commits), then audit with `verify-after-pull.sh`. `scripts/start.sh` does both.
- **Don't push while LV is editing.** Lovable would push its work to a `lovable-sync` branch, and you'd have to merge it.
- **Never rewrite pushed history.** Lovable rewrites its copy to match, and project history can be lost.
- **PR review:** to have LV work on a branch, pick it in Lovable's branch picker (Project settings → Git) while it isn't editing.
- **Spec Kit:** leave its git extension off; per-feature branches fight the single synced branch.

## 11. Recovery

**LV changed a CC-owned file.** Read the diff first: it may be a real fix in the wrong lane. If it's wrong, restore that file with `git restore --source=<commit> -- <path>`. If it's right, keep the behavior and make the code yours. Log it. If it happens again, add a rule to `control-center/lovable-knowledge.md`.

**The live site broke.** `git revert <commit>` on `main`, push, and ask Sir to publish. (Lovable can also restore an earlier version from its history.) Then fix the cause as a normal slice.

**CC edited an LV-owned file.** Log it and tell LV in the next prompt.

## 12. Env values and secrets

| Location | What goes there | Who sets it |
|----------|----------------|-------------|
| `.env` (committed) | Public build values Lovable Cloud writes (`VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, `VITE_SUPABASE_PROJECT_ID`). Don't gitignore it: previews and published builds read it | Lovable |
| Lovable editor → Settings → Secrets | Backend secrets on Lovable Cloud (Stripe, OpenAI…) | Sir |
| Supabase dashboard → Edge Functions → Secrets | Backend secrets, only with your own Supabase project | Sir |
| `.env.local` (gitignored) | Personal overrides for local dev | Sir |

- `.env.example` lists every variable the code reads, without values. Never copy it over your env: an empty `VITE_SUPABASE_URL=` in `.env.local` overrides the committed value and breaks the app.
- Secrets never appear in prompts, chat, code, `.env`, commits or docs. An LV prompt that needs one names it and tells LV to ask through the secure secret input.
- Lovable edits `package.json` and the lockfile when it adds packages; CC uses the project's package manager. If both add a package at different versions, CC reconciles after the pull.
