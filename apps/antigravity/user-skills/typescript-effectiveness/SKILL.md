---
name: typescript-effectiveness
description: >-
  Strict TypeScript architecture, type-safety, and Vitest testability rules for
  Next.js routes, Prisma services, and TS modules.
---

# TypeScript Effectiveness (Aligned with `personal-site-architecture`)

This skill pairs composable, decoupled module boundaries ("marbles") from `personal-site-architecture` with strict TypeScript and deterministic Vitest verification.

## 1. Module Boundaries & Dependency Injection

- **Separate pure logic from I/O:** Keep cryptographic transforms, claim normalization, and authorization decisions in pure `src/lib/` modules (`keycloak-claims.ts`, `oidc-pkce.ts`, `document-authz.ts`) rather than burying them inside Next.js `route.ts` files.
- **Keep `route.ts` App-Router compliant:** Put testable handler factories (e.g., `createSessionRouteHandlers`) in `src/lib/` and export only HTTP methods (`GET`, `POST`, etc.) from `src/app/api/**/route.ts` so `next build` never rejects custom exports.
- **Inject transport & clocks:** Pass `fetchImpl`, `now`, `ReplayStore`, `ObjectStoreReader`, and `PresignedUrlSigner` via config interfaces so Vitest tests run deterministically offline without monkey-patching globals.

## 2. Strict TypeScript Hygiene (`tsc --noEmit`)

- **Avoid `Omit<T, K>` on index-signature interfaces:** Interfaces extending `JWTPayload` (`[propName: string]: unknown`) collapse named keys when passed through `Omit<...>`. Define a clean input interface (`SessionClaims`) separately from the extended payload (`SessionPayload extends JWTPayload`).
- **Discriminated Result Unions:** Prefer explicit `{ ok: true; ... } | { ok: false; status: ...; error: string }` return types over throwing untyped errors across service boundaries.
- **Zero-bloat dependencies:** Prefer Node built-ins (`node:crypto`, `URL`, `URLSearchParams`, `AbortController`) and audited primitives (`jose`, `@prisma/client`) over heavy cloud SDKs when running self-contained Docker stacks.

## 3. Database & Parallel Vitest Verification

- **Isolate worker schemas:** Use a Vitest `globalSetup` schema pool (`vitest_worker_1..N`) in a dedicated `*_test` database with `maxWorkers` <= `WORKER_SCHEMA_COUNT` and direct numeric `VITEST_WORKER_ID` slot mapping so parallel test files never collide.
- **Idempotent seeding:** Always use `upsert` keyed by unique fields in `prisma/seed.ts`; never rely on destructive `deleteMany()` wipes in shared dev environments.
- **Gate everything with two checks:** After every TypeScript change, run both `npx tsc --noEmit` and `npm test` and confirm zero errors before committing.
