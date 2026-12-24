# Workflow Guide — {{PROJECT_NAME}}

How the three agents fit together. The working rules are in `CLAUDE.md` and the skills; this page is for people, and for paste mode.

## The loop

```
CC plans a slice
 ├─ frontend only ──▶ CC builds, verifies, commits ──▶ done
 └─ needs backend
      ▼
    CC updates the contract and pushes            (contract-writer)
      ▼
    CC sends one LV prompt for the slice          (lv-prompt-writer)
      │   LV pauses? Sir decides, CC relays
      ▼
    CC pulls, audits, reads the diff, smoke-tests (lv-review)
      ▼
    CC wires the frontend
      ├─ risky or user-facing ──▶ CW tests from a brief (cw-brief-writer → cw-report-triage)
      ▼
    CC closes the session                         (update-control-center)
      ▼
    Sir publishes
```

## What costs what

| Resource | Spent by | Keep it low by |
|----------|----------|----------------|
| Lovable credits | Every `send_message`, plan turns included | One complete prompt per slice; frontend work stays with CC |
| CC's context | Everything it reads, on every later turn | `scripts/start.sh` instead of opening files; local diffs by path; quiet scripts |
| A CW run | A second context | Only for risky or user-facing flows |

## With Spec Kit (optional)

`/speckit-specify` → `/speckit-plan` → `/speckit-tasks` write `specs/NNN-<feature>/`. Then `bash scripts/spec-lanes.sh` splits the open tasks by `OWNERSHIP.md`: LV's go out in one prompt, CC's run with the exact `/speckit-implement` line the script prints. Stock `/speckit-implement` would build LV's tasks too.

## Paste mode (no Lovable MCP)

1. CC writes the prompt as usual and asks Sir to paste `control-center/lv-prompts/LV-[NAME].md` into Lovable.
2. LV builds and writes `control-center/lv-responses/LV-[NAME]-response.md`, or a file in `lv-blockers/` if stuck.
3. CC runs `lv-review` and reads that file as LV's reply.
4. When `lovable-knowledge.md` changes, Sir pastes it (without the opening comment) into Project settings → Instructions.

## Folders

```
control-center/
├── build-state.md          NOW block + last 3 sessions (read at session start)
├── build-state-archive.md  older sessions (created by rotate-build-state.sh)
├── architecture.md         routes, tables, endpoints, contracts, integrations
├── roadmap.md              milestones
├── lovable-knowledge.md    canonical copy of LV's Project Instructions
├── checklists/             multi-session work
├── lv-prompts/             CC → LV, with the outcome of each
├── lv-responses/           LV → CC, paste mode only
├── lv-blockers/            LV is stuck, paste mode only
├── cw-briefs/              CC → CW
└── cw-reports/             CW → CC
```
