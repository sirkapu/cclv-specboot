# src/contracts/

The request and response types of every backend endpoint. CC owns them; both sides build against them.

- The frontend imports from `@/contracts/<name>` and never redefines a shape.
- **TanStack Start:** LV's server functions import them too.
- **Vite + Edge Functions:** Deno can't import them, so CC pastes the contract verbatim into the LV prompt.
- The contract changes first, then the endpoint and the hooks. How to write one: the `contract-writer` skill.

## Inventory

| Contract file | Endpoint | Status |
|---------------|----------|--------|
| (none yet) | — | — |
