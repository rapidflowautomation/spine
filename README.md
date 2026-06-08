<p align="center">
  <img src="assets/banner.svg" alt="Spine — the Claude Code harness, packaged" width="100%">
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-F4A24B" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/release-v1.0.0-F4A24B" alt="Release v1.0.0">
  <img src="https://img.shields.io/badge/Claude_Code-plugin-1E2A3A" alt="Claude Code plugin">
</p>

# Spine

**A reusable build harness for Claude Code — session hooks, code-rule skills, cross-session continuity scaffolds, and MCP config, bundled into one installable plugin.** Drop the same session discipline onto any project with a single install.

Spine is *portfolio-general*: it carries process and structure, never one product's domain logic. Install it on any repo and the harness is the same.

---

## Why Spine exists

> A good setup with an average model beats a bad setup with the best model on earth.

The model is the engine; the **harness** is the rest of the car. A surprising amount of a Claude Code session's quality comes not from the model but from the context around it — what it reads when it opens, the rules that hold every single time, and the state it leaves behind when it closes.

The problem is that most of that scaffolding gets rebuilt by hand — in every project, and worse, in every *session*. You hand-craft a "where were we?" seed prompt on Monday, re-explain your conventions on Tuesday, and rediscover Thursday what Tuesday already figured out. That re-derivation is a tax, and it compounds.

Spine removes the tax by packaging a proven harness. From the **first session on any project**, you get:

- **Automatic orientation** when a session opens — git state, the last handoff, what's still unproven.
- **Self-enforcing conventions** for commits, error handling, and testing that load exactly when they're relevant.
- **A clean, file-based handoff** between sessions, so Thursday's session inherits Tuesday's context instead of rediscovering it.
- **Real-time documentation and web search** wired in, so the model writes code against *current* APIs, not its training cutoff.

## Install

```text
/plugin marketplace add rapidflowautomation/spine
/plugin install spine@spine
```

Then run `/reload-plugins` (or start a new session) to apply it.

## What's inside

Spine bundles five kinds of harness component. Each is portable and product-agnostic.

### Session hooks — orient on open, archive on close
A `SessionStart` hook runs a fast, read-only preflight (`init.sh`) that prints git state, your handoff's *immediate next step* and *current state*, any unproven rows in your feature ledger, and your runtime versions — so the session opens already oriented. A `SessionEnd` hook archives the current handoff to a dated history file so nothing is lost. The preflight reads only; it runs no tests, no build, no lint, and never prints a secret.

### Skills — conventions that load when they're needed
- **commits** — atomic, conventional commits; one logical change per commit.
- **error-handling** — a consistent contract for thrown errors vs. result types, what gets logged, and a *fail-loudly, never silently fall back* rule.
- **testing** — write tests alongside each feature (never deferred); isolation-first for multi-tenant work.
- **handoff** — writes the cross-session handoff with a fixed structure (what changed, current state, key decisions, what to avoid, the single next step).

Skills load on demand, so they cost nothing until the relevant work comes up.

### `/self-review` — a solo pull-request review
A command you invoke before committing. It reviews your own diff as if it were someone else's PR — running an anti-patterns checklist, an isolation check, and a UI-state check — and prints a `SHIP | NEEDS WORK` verdict. Most of the value of a paid PR-review bot, at zero marginal cost.

### Continuity scaffolds — state lives in files, not in your head
Empty, ready-to-copy templates for the three cross-session artifacts:
- **`HANDOFF.md`** — the narrative session state.
- **`feature_list.json`** — a machine-readable proof ledger, one row per capability, with the invariant *a capability isn't "passing" without a named passing test*.
- **ADR template** — one decision record per file, numbered and immutable once accepted.

### MCP config — current docs and web search
A bundled `.mcp.json` wires in two servers: **context7** (version-specific library documentation, on demand) and **exa** (real-time web search built for agents). Both connect over HTTPS.

## How a session flows

1. **Open.** The `SessionStart` hook fires `init.sh`; Claude is handed the current state and orients itself.
2. **Work.** Skills auto-load as the task calls for them; `context7`/`exa` fetch current docs and search results on demand.
3. **Review.** Run `/self-review` over your diff before committing.
4. **Close.** The `handoff` skill writes the updated `HANDOFF.md`, and the `SessionEnd` hook archives the prior one — so the next session starts oriented again.

## Configuration

- **Templates use fill-in tokens.** Anywhere a value is project-specific, the file carries a loud `<ANGLE_BRACKET>` token plus a short "fill these in" header listing each one. `grep '<[A-Z_]*>'` finds anything you haven't filled.
- **MCP keys.** `context7` works with no key. `exa` works out of the box on the bundled config; if your exa usage tier requires a key, set `EXA_API_KEY` in your environment.

## Compatibility

- The hooks are portable **bash**. On Windows, run inside Git Bash. The pack is cross-platform by design — no OS-specific commands are baked into the harness.
- No secrets ship in this repo, and the only executable surface is two small, read-only-by-intent bash hooks.

## Status

**v1.0.0 — first stable release.** Built, validated (`claude plugin validate`), self-install-verified on a clean checkout, and security-scanned with NVIDIA SkillSpector. Pin to the `v1.0.0` tag for stability.

## License

MIT — see [LICENSE](LICENSE).
