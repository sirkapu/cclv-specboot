---
name: lv-prompt-writer
description: Write and send a Lovable (LV) prompt, and handle its reply or pause. Use when a slice needs backend work (server or edge function, migration, RLS, auth, secrets) or when Spec Kit's LV tasks are ready to send.
---

# lv-prompt-writer

Every message spends Lovable credits and commits to the synced branch. Aim for one complete prompt per slice.

## 1. Before writing

- **Is it LV's lane?** `bash scripts/lib/lanes.sh <path>...`. If CC owns it, do it yourself. If it's both, LV ships the backend and you wire the UI.
- **Batch.** Put everything this slice needs from LV in one prompt.
- **Contract first.** New or changed endpoint: update `src/contracts/` (`contract-writer`), commit and **push**. LV reads the synced branch, so an unpushed contract doesn't exist for it.
- **Spec Kit:** the LV IDs from `bash scripts/spec-lanes.sh` are the scope. Split MIXED tasks first.

## 2. Write it

Save `control-center/lv-prompts/LV-[NAME].md` from the `TEMPLATE.md` there; delete sections that don't apply. Contracts: on TanStack Start name the file and quote only the types that change; on Vite + Edge Functions paste them verbatim, because Deno can't import them. Don't repeat LV's standing rules: Lovable already adds its Project Instructions to every message.

## 3. Send it

Send the file's body with `send_message` and the project ID from `CLAUDE.md`.

- **Routine slice:** send it directly. The call waits for LV, up to 600 s. To build your own lane meanwhile, pass `wait: false`.
- **Major or ambiguous slice:** send it with `plan_mode: true`. LV plans without editing and pauses on `plan--show`. Show Sir the plan. `respond_to_approval` with `approved` **starts the build**, so approve only when Sir wants it built. To change the plan, reject it with the reason.
- Don't push to the synced branch while LV is editing.

## 4. Handle the result

If it timed out (`in_progress`) or you didn't wait, call `get_message` with the `message_id`, the `thread_id` and `wait_seconds: 55`, and repeat. Read `response.status`; the top-level status never becomes terminal. Never resend the prompt.

| `response.status` | Do |
|-------------------|----|
| `completed` | Go to the `lv-review` skill |
| `awaiting_input` with an `awaiting_input` object | Show Sir the `tool_id` and `params`. Relay Sir's decision with `respond_to_approval` (`event_id` plus the turn's top-level `message_id`) |
| `awaiting_input` with `requires_secure_form`, or without the object | A secret or a credit check-in: send Sir to `editor_url` |
| `stopped` or `error` | Read what LV managed, then send a narrower prompt |

**Never send a new message over a pause**: it rejects LV's pending step. **Open questions:** LV can ask without pausing. Check `list_open_questions` and answer with `answer_question` *before* the next `send_message`, which closes them all. A question written in the reply text is answered with a normal message.

No MCP? See "Paste mode" in `control-center/workflow-guide.md`.

## When it goes wrong

| Symptom | Cause and fix |
|---------|---------------|
| LV's shape differs from the contract | It wasn't pushed, or wasn't pasted on the edge-function stack. Fix that, then send one follow-up |
| LV asks for names or types | The prompt skipped "Implementation details" |
| The contract turns out wrong mid-build | Change the contract first, then send the follow-up. Don't bend the frontend to whatever LV shipped |
