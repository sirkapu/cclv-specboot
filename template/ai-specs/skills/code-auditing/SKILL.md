---
name: code-auditing
description: Run a code-quality audit (security, types, dead code, dependencies, performance) and write a report. Use only when asked for an audit, or before a major release.
---

# code-auditing

An audit reports; it doesn't fix. Run the phases asked for (all of them before a release) and summarize command output instead of pasting it.

**1. Security**
- Vulnerable packages: `npm audit --omit=dev` or `bun audit`.
- `.env` is committed on purpose and must hold public values only. `git ls-files | grep -E '\.env\..*local|\.env\.local'` must print nothing.
- Server keys in client code: `grep -rnE "service_role|sb_secret_|sk_live_" src/ --include='*.ts' --include='*.tsx' | grep -vE '\.(server|functions)\.ts:'`.
- Every table in the migrations has RLS enabled and policies. Payment amounts and permissions are decided on the server.
- Public endpoints and webhooks validate input and verify signatures.

**2. Types:** `any`, `@ts-ignore` and unchecked `as` casts in `src/`; strict mode on.

**3. Dead code:** `npx knip`. Mention findings; don't delete.

**4. Performance:** build size and the largest chunks, oversized images, routes that aren't split (Vite), subscriptions without cleanup.

**5. Standards:** file ceilings, inline API shapes, components that call the backend directly instead of through a hook.

**6. Dependencies:** `npm outdated`. Flag deprecated or abandoned packages.

Write `docs/reports/YYYY-MM-DD-audit.md`: commit audited, findings by severity with `file:line` evidence, a prioritized plan, and what was not checked. Tell Sir about security criticals right away. Findings in LV's lane go into one LV prompt.
