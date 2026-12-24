---
name: kb-sync
description: Sync control-center/lovable-knowledge.md into Lovable's Project Instructions. Use after editing that file, or when LV's lanes, stack or standing rules change.
---

# kb-sync

Lovable adds its Project Instructions (10,000 characters at most) to **every** message, so each line there is paid for on every turn. Keep only standing rules: per-feature detail goes in the LV prompt, project state in `build-state.md`. The repo file is the canonical copy and doesn't sync by itself.

1. Edit `control-center/lovable-knowledge.md`. The opening HTML comment isn't synced. Commit.
2. Build the body and check its size in characters:

```bash
awk 'c == 0 && /-->/ {c = 1; next} c == 1' control-center/lovable-knowledge.md > "${TMPDIR:-/tmp}/lv-instructions.md"
wc -m < "${TMPDIR:-/tmp}/lv-instructions.md"   # above 0, at most 9500
```

   If it's 0, stop: syncing an empty string **clears** LV's instructions.

3. First sync on a project: read `get_project_knowledge`. `set_project_knowledge` **replaces** the whole field, so if there is content the file doesn't have, merge it into the file first, or ask Sir.
4. Push the body with `set_project_knowledge`, then read it back and compare.
5. Note it in the session's `build-state.md` entry.

No MCP? Ask Sir to paste the body into Lovable → Project settings → Instructions.

Workspace instructions and workspace skills affect every project in the workspace. Never change them without Sir's go-ahead.
