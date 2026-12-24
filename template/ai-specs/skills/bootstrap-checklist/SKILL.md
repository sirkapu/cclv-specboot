---
name: bootstrap-checklist
description: Track a multi-step task across sessions with a checklist file. Use for work of 5+ steps that may outlive this session.
---

# bootstrap-checklist

For work that fits in one session, use the built-in task list instead.

1. Create `control-center/checklists/<name>.md`:

```markdown
# <Task> — Progress

## Tasks
- [ ] 1. <step> → verify: <check>
- [ ] 2. ...

## Resume notes
(what a fresh session needs: where you stopped, which file, what is half done)
```

2. Tick each box right after its check passes, not in batches.
3. Before pausing, rewrite the resume notes.
4. To resume: `scripts/start.sh` lists open checklists. Read the file and continue from the first unticked box.
5. When it's done, move it to `control-center/checklists/archive/`.
