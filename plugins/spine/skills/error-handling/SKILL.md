---
name: error-handling
description: Error-handling contract -- thrown errors vs result types, user-facing vs internal, structured logging, no silent fallbacks. Load when writing try/catch, result types, error responses, or logging.
---

## Fill these in

This skill uses fill-in tokens. Run `grep '<[A-Z_]*>'` to find every blank before adopting it in a project:

- `<OBSERVABILITY_TOOL>` -- your error-observability integration (e.g. Sentry, Datadog, Honeybadger). Replace console.error calls and the placeholder below once wired up.

## Thrown vs Result contract

| Layer | Convention |
|---|---|
| Internal / library functions | Throw typed errors (`class AppError extends Error { code: string }`) |
| Service / action handlers | Return explicit result types -- never throw to the caller |
| HTTP routes / endpoints | Return typed JSON responses -- never let unhandled exceptions propagate |

```ts
type Result<T> =
  | { ok: true; data: T }
  | { ok: false; error: string; code?: string }
```

Callers of service/action handlers always check `result.ok` before using `result.data`.

## User-facing vs internal

| What the user sees | What gets logged |
|---|---|
| Short, plain, actionable sentence | Structured object with full context |
| No error codes, no stack traces, no internal detail | `{ error: e.message, stack: e.stack, ...relevantContext }` |
| Inline, scoped to the failing component | Sent to `console.error` until `<OBSERVABILITY_TOOL>` is wired |

**Never expose** to the client: stack traces, database/ORM error codes, raw query text,
internal file paths, or anything from `e.message` that leaks implementation detail.

## Structured logs over prose

Log objects, not strings:

```ts
// Wrong
console.error("Item not found for userId " + userId)

// Right
console.error({ event: "item_not_found", userId, path: req.url })
```

Always include the fields that identify what failed and where: the relevant entity IDs,
the operation name (route path or action name), and any external-call context.

## API error responses

Return JSON error bodies with consistent `code` strings so callers can branch without
parsing message text:

```ts
return Response.json({ error: "rate_limited", resetAt: "..." }, { status: 429 })
return Response.json({ error: "not_found" }, { status: 404 })
return Response.json({ error: "invalid_input", details: ... }, { status: 400 })
```

Use stable, lowercase `code` strings. Callers depend on them -- treat them as a contract.

## No-silent-fallback rule

Never return a default or empty value when the real value failed to load. Surface the
error. A missing resource is a 4xx response or an explicit error result, not a silently
empty object.

## Surface errors; don't swallow them

Transient errors (network, rate-limits, external-service failures) must surface immediately
so the caller can decide to retry or abort. Silent retries consume resources without user
consent. Reserve automatic retry only for failures that are definitively recoverable and
idempotent (e.g. schema-validation failures on a re-parseable response).

## What never appears in error messages shown to users

- "Error:", "Exception:", "Failed to fetch" (raw browser/runtime defaults)
- Database or ORM error codes (internal implementation detail)
- Stack traces or internal file paths
- Raw external-service response text
- "Try again later" without context -- say what failed and whether a re-run is safe
