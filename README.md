# Spine

An open-source Claude Code plugin that bundles a reusable build harness — session hooks, code-rule files, cross-session continuity scaffolds, skills, and MCP config — so the same session discipline drops onto any project with one install.

Spine is portfolio-general: it carries process and structure, not any one product's domain logic.

## Install

```
/plugin marketplace add rapidflowautomation/spine
/plugin install spine@spine
```

## What's inside

- **Session hooks** — `SessionStart` / `SessionEnd` wired to a portable preflight (`init.sh`) for automatic orient-on-open and clean handoff-on-close.
- **Code-rule files** — testing, error-handling, and commit conventions that self-enforce.
- **Continuity scaffolds** — empty templates for a handoff file, an ADR log, and a machine-readable feature ledger.
- **Skills** — handoff and self-review.
- **MCP config** — a project-scoped pattern for real-time docs and search.

Templates use angle-bracket tokens (e.g. `<PRODUCT_NAME>`) with a "fill these in" header so each piece is product-agnostic until you wire it to a project.

## Status

Early. The marketplace structure is in place; harness components land incrementally. Pin to a commit for stability until a tagged release exists.

## License

MIT — see [LICENSE](./LICENSE).
