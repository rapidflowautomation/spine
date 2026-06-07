---
name: testing
description: Testing principles -- isolation-first coverage order, write-alongside rule, no-silent-mocking, and runner setup guidance. Load when writing or planning tests, setting up a test runner, or adding a feature that needs coverage.
---

## Fill these in

This skill uses fill-in tokens. Run `grep '<[A-Z_]*>'` to find every blank before adopting it in a project:

- `<UNIT_RUNNER>` -- your unit/integration test runner (e.g. Vitest, Jest). Covers pure logic, schema validation, service functions, and data-layer isolation tests.
- `<END_TO_END_RUNNER>` -- your end-to-end test runner (e.g. Playwright, Cypress). Covers flows that require a running server: async rendering, auth redirects, cross-tenant UI flows.
- `<TENANT_MODEL>` -- how your project enforces tenant isolation (e.g. app-layer filter, row-level security, ACL middleware). The choice is load-bearing -- record it as an ADR or equivalent decision record before the first isolation tests ship.

## Runner split

| Layer | Runner | What it covers |
|---|---|---|
| Unit / integration | `<UNIT_RUNNER>` | Pure logic, schema validation, service functions, **data-layer isolation** |
| E2E | `<END_TO_END_RUNNER>` | Flows requiring a running server: async rendering, streaming routes, auth redirects, cross-tenant UI |

E2E tests must run against a precompiled/started server, not a dev server. This eliminates
cold-compile flakiness and ensures the same binary that runs in production is what the
tests exercise. `<END_TO_END_RUNNER>` config should enforce `reuseExistingServer: false` (or
equivalent) to prevent accidental attachment to a running dev/prod server.

## The non-negotiable: isolation tests come first

### For any multi-tenant product

**The property:** one tenant can never read or write another tenant's rows.

Isolation tests are the **FIRST coverage priority**. They must exist before any new data
path ships, and must backfill all existing data paths before those paths are considered done.

### Use the same runtime access path

Isolation tests MUST connect to the database via the same path the application uses in
production -- never through a privileged bypass (a direct superuser connection, or any path
that activates a separate enforcement layer such as row-level security).

If tests use a privileged path, your `<TENANT_MODEL>` enforcement may be silently covered
by that alternate layer. The isolation test passes. Production leaks. **This is a
false-green suite.**

### Real database, never mocked

Isolation tests use a real database. Each test runs inside a transaction that is rolled
back after the test. The database layer is **never mocked** in isolation tests -- a mock
cannot prove isolation.

### Meta-test requirement

The isolation test suite MUST include at least one meta-test:

1. Deliberately disable your `<TENANT_MODEL>` enforcement for one query.
2. Assert the isolation test **fails** (i.e., Tenant B can read Tenant A's row).

If the meta-test passes (isolation holds even without enforcement), the test is on a
privileged connection path that is masking the gap. The meta-test MUST fail when enforcement
is disabled. This proves the suite has teeth.

## Write-alongside rule

Tests ship with each feature in the same commit. There is no "testing phase." A route or
service function without a test is incomplete.

## No-silent-mocking rule

- **Mock external service transports** (AI APIs, payment providers, email services) for
  unit/integration tests -- no live calls.
- **Assert the real logic runs** against that mock: request builders, schema parsers,
  response handlers.
- **Never mock the thing under test.** A service function that is entirely mocked is not
  tested.
- **Never mock the tenancy lookup** in isolation tests -- call the real function against
  the test database.

## Coverage order

Build in this order; do not skip ahead:

1. **Data isolation** (if multi-tenant) -- backfill all existing data paths first.
2. **Schema / boundary validation** -- all input schemas; all external-call output contracts.
3. **Core business logic** -- functions that derive key outputs from validated inputs.
4. **Auth boundaries** -- unauthenticated requests return 401; unauthorized return 403.

## Runner setup checklist

When configuring the test runners for a new project, confirm:

- The test database connection uses the same path the application uses at runtime (not a
  privileged bypass). This is the single most dangerous misconfiguration -- a false-green
  isolation suite is worse than no isolation suite.
- `<UNIT_RUNNER>` config excludes E2E files; `<END_TO_END_RUNNER>` config excludes unit files.
- The E2E harness starts a fresh precompiled server, not a dev server.
- The first isolation tests include the meta-test before anything else ships.
