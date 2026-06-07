---
description: Solo PR-review checklist -- run over your own diff as if it were someone else's PR. Invoke manually as /self-review before committing.
---

## Fill these in

- `<DATA_ACCESS_GLOBS>` -- glob patterns for your data-access and schema files (e.g. `prisma/**`, `lib/db/**`, `*.prisma`).
- `<SERVICE_HANDLER_GLOBS>` -- glob patterns for your API routes and service handler files (e.g. `app/api/**`, `lib/actions/**`, `src/routes/**`).
- `<TENANT_MODEL>` -- same token as in the testing skill; how your project enforces tenant isolation.

Review your own diff as if it were someone else's PR. Work through each pass in order.
After printing the report, STOP -- do not auto-fix anything.

---

## Step 1 -- Discover changed files

Run:

```bash
git diff --name-only HEAD
git diff --staged --name-only
```

Combine and deduplicate. If both are empty, stop: "No changes detected -- nothing to review."

Categorise files:
- **Data-access / schema files:** `<DATA_ACCESS_GLOBS>`
- **API routes / service handlers:** `<SERVICE_HANDLER_GLOBS>`
- **UI components:** `**/*.tsx`, `**/*.jsx`
- **Library / service functions:** other `.ts` / `.tsx` files outside the above categories
- **Tests:** `**/*.test.ts`, `**/*.test.tsx`, `**/*.spec.ts`, `**/*.spec.tsx`

---

## Step 2 -- Isolation pass (if multi-tenant)

For every data-access / schema file and API route / service handler in the diff:

1. For each data-access call, confirm your `<TENANT_MODEL>` enforcement is applied --
   filter, row-level security, or equivalent -- on every query.
2. For raw query calls, confirm the tenant filter appears explicitly in the query string.
3. For privileged / bypass paths (webhooks, background jobs), confirm explicit tenant
   filtering is present even when the normal enforcement layer is inactive.

**A missing tenant filter is a POTENTIAL PROD ISOLATION GAP, not a style issue.**

---

## Step 3 -- Anti-pattern pass

Scan all changed `.ts` and `.tsx` files for:

1. **Silent fallback / empty catch** -- `catch {}`, `catch (e) {}` with no body, or catch
   blocks that swallow the error and return a default value silently.
2. **`ok: true` after error** -- any code path that returns `{ ok: true }` (or 200) after
   catching or detecting an error condition.
3. **Untyped `any`** -- `any` in service, handler, or library code (not in test files,
   not in generated code).
4. **`console.log` in production paths** -- bare `console.log(` in production source files
   (excluding test files). `console.error` with a structured object is acceptable;
   bare `console.log` is not.
5. **Missing schema validation at an API boundary** -- an API route or service handler
   that reads request input without a `safeParse`, `parse`, or equivalent validation call.
6. **Magic numbers / strings** -- numeric literals (not 0/1) or quoted limit/timeout
   values outside a dedicated constants module.
7. **Mocking the subject under test** -- in a test file, mocking a module that is also
   the primary subject of the test assertions.

---

## Step 4 -- Error-handling conformance

For changed **service / action handlers** (matching `<SERVICE_HANDLER_GLOBS>`):

- Return type is an explicit result type (`{ ok: true; data: T } | { ok: false; error: string; code?: string }`).
- Caller checks `result.ok` before using `result.data` (if caller is also in the diff).

For changed **API route handlers** (matching `<SERVICE_HANDLER_GLOBS>`):

- Error responses use a structured JSON body with a consistent code string (`{ error: "code_string" }`).
- No error message, stack trace, database/ORM error code, or raw query text leaks into the
  response body.
- No unhandled promise (missing `await` or `try/catch` around async data-access calls).

---

## Step 5 -- UI states (if UI files changed)

If any UI component files (`.tsx`, `.jsx`) are in the diff, verify the relevant states are
handled for each changed component:

- **Empty** -- no-data state rendered?
- **Loading** -- loading indicator present?
- **Error** -- inline error state, scoped to the failing component?
- **Success** -- success feedback is inline, not a floating toast?
- **Partial** -- if the component can show partially-loaded data, is that state handled?
- **Inert / deferred-wiring** -- if any interactive elements are not yet wired up, are
  they visually disabled or clearly inactive (not silently broken)?

---

## Step 6 -- Test coverage (write-alongside rule)

For each new or substantially changed service function or API route in the diff:

1. Is a corresponding test file also in the diff?
2. If the function accesses tenant-scoped data, is an isolation test also in the diff?
3. If a test IS present, does it avoid mocking the subject under test?

Flag: any new data-access function or route without a companion test in this diff.

---

## Output

```
## /self-review report

### Isolation
<findings or -- none -->

### Anti-patterns
<findings or -- none -->

### Error-handling
<findings or -- none -->

### UI states
<findings or -- none -- or N/A (no UI files)>

### Tests
<findings or -- none -->

---
Verdict: SHIP | NEEDS WORK
Most important finding: <one sentence, or "All passes clean." if SHIP>
```

SHIP = all passes show "-- none --". NEEDS WORK = any finding. Do not propose fixes.
