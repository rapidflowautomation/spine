#!/usr/bin/env bash
# session-end.sh -- Spine session-close hook (deterministic cleanup only).
#
# What it does: archives the current HANDOFF.md to handoff-history/ with a UTC
#   timestamp filename, then prints a concise session-close line (timestamp, branch,
#   working-tree state). It runs NO LLM turn, writes NO handoff content -- the
#   handoff skill is responsible for writing HANDOFF.md during the session.
#
# How it runs: invoked automatically by the SessionEnd hook (wired in hooks.json)
#   and runnable manually as:
#       bash hooks/session-end.sh
#   Always invoked via `bash` -- no exec bit is required (and none is relied upon).
#
# Fill these in: none. The script auto-detects the project root -- no tokens.
#
# Safety: never uses `set -e` (every step is individually guarded) and always
#   exits 0 -- resilient to crash/interrupt conditions at session end.

# Project root: SessionEnd sets CLAUDE_PROJECT_DIR; fall back to the current dir.
ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$ROOT" 2>/dev/null || true

TIMESTAMP="$(date -u '+%Y%m%d-%H%MZ' 2>/dev/null || echo 'unknown')"

# Archive HANDOFF.md if it exists.
if [ -f HANDOFF.md ]; then
  ARCHIVE_DIR="handoff-history"
  if [ ! -d "$ARCHIVE_DIR" ]; then
    mkdir -p "$ARCHIVE_DIR" 2>/dev/null || true
  fi
  DEST="${ARCHIVE_DIR}/HANDOFF-${TIMESTAMP}.md"
  # Never overwrite an existing archive (timestamps are unique to the minute;
  # a suffix loop guards the rare same-minute double-fire).
  if [ -f "$DEST" ]; then
    n=2
    while [ -f "${ARCHIVE_DIR}/HANDOFF-${TIMESTAMP}-${n}.md" ]; do
      n=$((n + 1))
    done
    DEST="${ARCHIVE_DIR}/HANDOFF-${TIMESTAMP}-${n}.md"
  fi
  cp HANDOFF.md "$DEST" 2>/dev/null && echo "[ok]   archived HANDOFF.md -> $DEST" \
    || echo "[warn] could not archive HANDOFF.md (cp failed)"
else
  echo "[info] no HANDOFF.md to archive (run started clean or handoff skill not yet run)"
fi

# Print session-close line: UTC timestamp, git branch, clean/dirty.
BRANCH="unknown"
TREE_STATE="unknown"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'unknown')"
  if [ -z "$(git status --porcelain 2>/dev/null)" ]; then
    TREE_STATE="clean"
  else
    TREE_STATE="dirty"
  fi
fi
echo "[session-end] ${TIMESTAMP} | branch: ${BRANCH} | tree: ${TREE_STATE}"

exit 0
