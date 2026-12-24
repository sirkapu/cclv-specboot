# BOOTSTRAP PROMPT — cclv-specboot

**Paste this into a Claude Code session opened inside your project's local clone.** To install by hand, see [INSTALL.md](./INSTALL.md).

---

You are Claude Code (CC). Install the **cclv-specboot** kit in this repo: you build the frontend, Lovable (LV) builds the backend over its MCP, and a QA subagent (CW) tests risky flows.

## 1. Preflight

Check these yourself and tell me only what's missing:

- This is a git clone of a repo connected to Lovable, with a clean working tree and dependencies installed.
- `claude --version` is 2.1.293 or later.
- The Lovable MCP is connected (`/mcp`). If not, offer `claude mcp add --transport http lovable https://mcp.lovable.dev`. Without it we work in paste mode.

## 2. Inputs

You need: project name, one-line tagline, audience, UI language, Lovable project ID. Work them out from the repo and the MCP (`list_projects`), and ask me only for what you can't find.

## 3. Install

```bash
git clone --depth 1 https://github.com/sirkapu/cclv-specboot.git /tmp/cclv-specboot
bash /tmp/cclv-specboot/bin/install.sh --name "…" --tagline "…" --audience "…" --language "…" --lovable-id "…" .
```

It never overwrites existing files. Do what its "Next steps" list says.

## 4. Fit it to the project

- Compare `OWNERSHIP.md` with the real folders and fix rows that don't match.
- If the project already has code, fill `control-center/architecture.md` (routes, tables, endpoints, integrations) and the `NOW` block of `build-state.md` from what you find. Facts only, short.
- Add project-specific rules to `CLAUDE.md` only if a session would go wrong without them. It's loaded every session.

## 5. Commit, push, sync

1. Run lint and build. Note failures that were there before you.
2. Commit `chore: install cclv-specboot` and push. Lovable reads `AGENTS.md` from the synced branch.
3. Run the `kb-sync` skill to load LV's Project Instructions. If the project already has some, merge them first.

## 6. Report

Tell me, briefly: the stack detected, what you installed and changed, whether LV's instructions are synced, problems you noticed, and the next slice you suggest. Don't start it.
