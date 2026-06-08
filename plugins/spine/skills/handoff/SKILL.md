---
name: handoff
description: Write or update HANDOFF.md at session end, capturing what changed, current state, decisions, landmines, and next step. Load when ending a session or when asked to write a handoff.
---

## Fill these in

- `<DECISION_RECORD_FORMAT>` -- link format for your project's decision records (e.g. `[ADR-0001](docs/adr/ADR-0001-title.md)`, `[RFC-001](rfcs/001-title.md)`). Used in the Key decisions section.

Rewrite `HANDOFF.md` at the repo root. Preserve the six-section structure below —
never add, remove, or rename sections.

## Sections (always present, in this order)

### ## What changed
Bullet the concrete things that changed this session: files created/edited, features built,
bugs fixed, migrations run. Lead with the file path or feature name.

### ## Current state
**Green** sub-section: what is working / deployed. **Known issues** sub-section: numbered
list of open issues with enough context to act on. Carry forward unresolved issues from the
prior file.

### ## Key decisions
Markdown table with columns: Decision Record | Decision | File. Carry forward ALL existing rows.
Add a new row for each decision recorded or ratified this session (format: `<DECISION_RECORD_FORMAT>`).

### ## What to avoid
Numbered list of concrete anti-patterns and landmines. Carry forward all existing items. Add
new items from this session. Remove items only when the underlying issue is permanently
fixed.

### ## Immediate next step
One or two sentences. The concrete next action — task, feature, or PR.

### ## Token usage this session
Brief prose (2–4 lines). Run `git log --oneline -5` for commit context. Describe what this
session produced, what was committed, and reference the prior session's key commit.

---

## Execution

1. Run `git log --oneline -5` (via Bash) to get recent commit shas.
2. Read current `HANDOFF.md` to carry forward existing content (issues, decision table, avoid list).
3. Write the updated `HANDOFF.md` with all six sections.
4. Print: `HANDOFF.md written — [N] sections, [M] decision rows, [K] known issues.`

**Do not** create a dated archive copy — git history is the archive.

---

## Templates

Three scaffold files live in `assets/` alongside this skill:

- **`assets/HANDOFF.template.md`** — the six-section handoff structure with italic
  placeholder prompts. Copy to `HANDOFF.md` at the project root when scaffolding a
  new project.
- **`assets/feature_list.template.json`** — empty proof ledger with field documentation.
  Copy to `feature_list.json` at the project root. Fields (`id`, `title`, `passes`,
  `e2e`) match what the `init.sh` preflight parses.
- **`assets/adr/adr-template.md`** — Nygard/MADR ADR structure. Copy into `docs/adr/`
  and number sequentially (e.g. `ADR-0001-title.md`).

These are structure-only — no project-specific content. Fill the placeholders as the
project accumulates decisions and verified features.
