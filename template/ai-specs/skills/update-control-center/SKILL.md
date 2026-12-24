---
name: update-control-center
description: Close a session that shipped code by updating control-center/. Use at the end of a session, or when asked to wrap up.
---

# update-control-center

Skip it if nothing shipped. Record only what the next session can't get from `git log` or the code.

1. **`build-state.md`:** rewrite the `NOW` block (5 to 10 lines: what is live, what is in progress, what is next, what waits on Sir). Then add a session entry at the top, 10 lines at most, in the format the file shows.
2. **Rotate:** `bash scripts/rotate-build-state.sh` keeps the last 3 sessions and archives the rest.
3. Only if it changed this session:

| Changed | Update |
|---------|--------|
| Routes, tables, endpoints, contracts, integrations | `architecture.md` |
| A milestone | `roadmap.md` |
| A new folder or kind of file | `OWNERSHIP.md` |
| A known issue appeared or was fixed | "Known issues" in `CLAUDE.md` |
| LV's standing rules | `lovable-knowledge.md`, then `kb-sync` |

4. Commit: `chore(control-center): sync after <slice>`.

Write a longer report (`docs/reports/`) only when Sir asks for one.
