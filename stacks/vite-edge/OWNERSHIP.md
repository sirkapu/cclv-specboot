# OWNERSHIP.md — {{PROJECT_NAME}}

Stack: **React + Vite SPA with Supabase Edge Functions** (Lovable projects created before 2026-05-13). LV's backend lives in `supabase/`.

Look a path up with `bash scripts/lib/lanes.sh <path>` instead of reading this file. Scripts parse the table: keep each row on one line, paths in backticks in the first column, owners comma-separated in the second.

- The **most specific** row wins: file-kind rows (`**/*.functions.ts`) first, then the path with the most literal characters.
- `Shared` means CC and LV may both edit. `Human` means no agent may.

## Ownership table

| Path | Owner | Notes |
|------|-------|-------|
| `src/components/**` | CC | Design system + product components |
| `src/components/ui/**` | LV | shadcn primitives (Lovable scaffolded) |
| `src/pages/**` | CC | Except auth pages |
| `src/pages/Auth/**` | LV | Login, signup, password reset (touches Supabase auth) |
| `src/contexts/**` | CC | Except AuthContext |
| `src/contexts/AuthContext.tsx` | LV | Session/JWT handling |
| `src/integrations/supabase/**` | LV | Generated types + client setup |
| `src/contracts/**` | CC | LV reads but never edits |
| `src/hooks/**` | CC | Except auth hooks |
| `src/hooks/useAuth*`, `src/hooks/useSession*` | LV | Auth hooks |
| `src/styles/**`, `src/index.css`, `src/App.css` | CC | Tokens, utility CSS |
| `src/lib/**` | CC | Sanitization, exporters, validators |
| `supabase/functions/**` | LV | All edge functions (Deno) |
| `supabase/migrations/**` | LV | SQL migrations + RLS |
| `supabase/**` | LV | Supabase config |
| `vite.config.ts`, `tsconfig.json`, `tsconfig.app.json`, `tsconfig.node.json`, `tailwind.config.ts`, `postcss.config.js`, `index.html`, `components.json`, `eslint.config.js`, `vitest.config.ts` | LV | Build config — CC never touches |
| `package.json`, `package-lock.json`, `bun.lockb`, `bun.lock` | Shared | Both add packages; CC reconciles version conflicts after a pull |
| `.lovable/**` | LV | Lovable metadata and plans |
| `.env` | LV | Committed public values written by Lovable Cloud — never secrets |
| `.env.local` | Human | Personal values for `npm run dev` — never committed |
| `.env.example` | CC | Documents required env vars |
| `AGENTS.md` | CC, LV | CC owns the `CCLV:BEGIN/END` block; Lovable owns its own `LOVABLE` block and the rules it appends |
| `CLAUDE.md`, `OWNERSHIP.md` | CC | LV/CW read; never edit |
| `control-center/**` | CC | LV/CW read |
| `control-center/lv-responses/**`, `control-center/lv-blockers/**` | CC, LV | LV writes here only in paste mode or for blockers |
| `control-center/cw-reports/**` | CC, CW | CW's reports + evidence |
| `docs/**`, `ai-specs/**`, `scripts/**`, `README.md` | CC | Standards, skills, scripts, docs |
| `.claude/**`, `.specify/**`, `specs/**` | CC | Claude Code config; Spec Kit specs, plans, tasks (if installed) |
| `GEMINI.md`, `.cursor/**`, `.vscode/**` | CC | Entry files for other IDE agents |
| `src/App.tsx`, `src/main.tsx` | Shared | App shell + router; Lovable edits it when it adds pages |
| `public/**`, `src/assets/**`, `.gitignore` | Shared | Static assets; ignore rules |
| `src/**` | CC | Anything in `src/` without a more specific row |

Crossings are logged under "Lane Crossings" (base.md §7), and `verify-after-pull.sh` flags silent ones. Whoever creates a new kind of path adds its row; if LV creates it, CC adds the row after the pull. Keep one lockfile per project.
