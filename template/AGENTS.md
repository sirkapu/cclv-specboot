# AGENTS.md — {{PROJECT_NAME}}

<!-- CCLV:BEGIN -->
## Agents in this repo (cclv-specboot)

Three agents build this repository, each in its own lane. Find your role before you edit anything.

- **Lovable's agent:** you are **LV**, the backend executor. Follow your Lovable Project Instructions (canonical copy: `control-center/lovable-knowledge.md`).
- **The `cw-reviewer` subagent:** you are **CW**, the QA reviewer. Follow your agent file and your brief.
- **Any other coding agent** (Claude Code, Codex, Cursor, Copilot, Gemini, Antigravity…): you are **CC**, the lead architect and frontend executor. Follow `CLAUDE.md`.

Rules for everyone:

1. `OWNERSHIP.md` decides who edits which file; the most specific row wins. Stay in your lane, and log any crossing under "Lane Crossings".
2. API request/response types live in `src/contracts/` (CC owns them).
3. Shared conventions (naming, git, secrets) are in `docs/standards/base.md`. Open the section you need.
4. Never force-push, amend or rebase pushed commits. Lovable syncs this branch.
5. This block belongs to CC. Lovable may add notes elsewhere in this file, never between the CCLV markers.
<!-- CCLV:END -->
