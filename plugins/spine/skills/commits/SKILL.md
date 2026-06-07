---
name: commits
description: Commit conventions -- atomic commits and conventional-commit message format. Load when staging changes, writing a commit message, or running git commit.
---

## Fill these in

This skill uses fill-in tokens. Run `grep '<[A-Z_]*>'` to find every blank before adopting it in a project:

- `<SCOPES>` -- your project's allowed commit scopes (comma-separated). Use the narrowest that fits.
- `<SPEC_SECTION>` -- reference to the documented decision this change traces to (spec section, ADR, or ticket). Used only when a change traces to a recorded decision; omit otherwise.

## Format

```
<type>(<scope>): <subject>

[optional body -- blank line above]

[optional footer -- decision references, breaking changes]
```

- **Subject:** imperative mood, <=72 characters. No period at the end.
- **Body:** explain *why*, not *what*. Omit if the subject is self-explanatory.
- **Footer:** `<SPEC_SECTION>: <short note>` when the commit enacts a recorded decision.

## Allowed types

| Type | When |
|---|---|
| `feat` | New user-visible feature |
| `fix` | Bug fix |
| `docs` | Documentation and project notes |
| `chore` | Tooling, config, deps, scripts |
| `refactor` | Internal restructure with no behaviour change |
| `test` | Tests only |
| `style` | Formatting, styling -- no logic change |
| `ci` | CI/CD configuration |
| `perf` | Performance improvement |

## Allowed scopes

`<SCOPES>`

Use the narrowest scope that fits. Multiple scopes in one commit is a sign the commit should be split.

## One-logical-change rule

One commit = one semantic unit of work. A feature + its test = one commit. A refactor that
touches multiple files for the same reason = one commit. Unrelated fixes never share a commit.

## Documented-decision cross-references

When a commit enacts a decision recorded elsewhere (a spec section, ADR, or ticket), add the
reference in the footer:

```
feat(api): add idempotency keys to the charge endpoint

<SPEC_SECTION>: enforce exactly-once charges
```

## What NOT to put in commit messages

- Session numbers: "Session 2.1 work", "Phase 2 start"
- Conversation references: "as discussed", "per user request", "as agreed"
- Placeholder messages: "WIP", "update", "fix", "changes"
- File lists as the subject: "update api-routes.md and data-model.md"
- Future-tense subjects: "will add rate limiting" (use imperative: "add rate limiting")
