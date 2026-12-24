# LV-[NAME]: [One-line title]

<!-- Save as control-center/lv-prompts/LV-[NAME].md. Delete every section and comment that doesn't apply. -->

## Context

Two or three sentences: what exists today and what this builds on. Name the files.

## Scope

1. [Exact deliverable, with its path]
2. ...

Out of scope: [what LV must not touch]

## Contract

<!-- TanStack Start -->
Import from `@/contracts/<name>` (already pushed). This slice adds or changes:

<!-- Vite + Edge Functions: paste the whole contract verbatim instead -->
```typescript
```

## Implementation details

- **Data:** tables, columns, types, constraints; who can read and write each row.
- **Endpoint:** name, who may call it, what it validates.
- **Errors:** each code and the message the user sees.
- **Idempotency, realtime, costs:** if it applies.
- **Secrets:** names only. Ask for the values through the secure secret input.

## Done when

- [ ] [A concrete check: input → expected result]
- [ ] Invalid input returns the contract's error variant.
- [ ] Another user's data is denied.

Reply using your Reply checklist. If anything is unclear, ask and stop before building.
