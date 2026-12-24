---
name: contract-writer
description: Define or change an API contract in src/contracts/. Use before any LV prompt that adds or changes an endpoint.
---

# contract-writer

1. **File:** `src/contracts/<endpoint>.ts`, kebab-case, matching the endpoint (`product-image.ts` for `product-image.functions.ts` or the `product-image` edge function).
2. **Types:** a request and a response. If the user can see a failure (invalid input, payment declined, a third party down), make the response a discriminated union:

```typescript
export interface GenerateFooRequest {
  topic: string;
  idempotencyKey: string; // on every endpoint that writes
}

export type GenerateFooResponse = GenerateFooSuccess | GenerateFooError;

export interface GenerateFooSuccess {
  success: true;
  foos: Array<{ id: string; title: string }>;
}

export interface GenerateFooError {
  success: false;
  code: 'invalid_topic' | 'provider_timeout' | 'internal_error';
  message: string;
}

export const isGenerateFooSuccess = (r: GenerateFooResponse): r is GenerateFooSuccess =>
  r.success === true;
```

3. **Constants** both sides need: timeouts, prices, credit costs. Only the ones this endpoint uses.
4. Add a row to the inventory in `src/contracts/README.md`.
5. Commit and push **before** sending the LV prompt.

Consumers import from `@/contracts/<endpoint>` and never redefine the shape. If LV needs a different shape, the contract changes first.
