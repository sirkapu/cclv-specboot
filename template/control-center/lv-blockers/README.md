# LV Blockers

In paste mode LV can't ask in chat, so when a prompt is ambiguous it writes `LV-[NAME]-blocker.md` here and stops instead of guessing. (Over the MCP, LV asks in its reply.) `scripts/start.sh` lists open blockers.

```markdown
# LV-[NAME] BLOCKER
- **Can't resolve:** [the ambiguity or conflict]
- **Tried:** [what, and the outcome]
- **Options:** 1. … 2. …
- **Recommendation:** [LV's pick and why]
```

CC resolves it with a clarified prompt and moves the file to `lv-blockers/archive/`.
