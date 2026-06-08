#!/usr/bin/env bash
# init.sh -- Spine session preflight (read-only orientation).
#
# What it does: prints a fast, read-only snapshot to orient a new session --
#   git state, the HANDOFF.md next-step/current-state, any unproven feature-ledger
#   rows, which env files are present (presence only), and runtime versions.
#   It runs NO tests/build/lint, writes nothing, and prints ZERO secret values
#   (env files are tested for existence only -- never read).
#
# How it runs: invoked automatically by the SessionStart hook (wired in hooks.json)
#   so its output is injected as session context, and runnable by hand as:
#       bash hooks/init.sh
#   Always invoked via `bash` -- no exec bit is required (and none is relied upon).
#
# Fill these in: none. The script auto-detects the project root, package manager,
#   and env files -- there are no tokens to fill.
#
# Safety: never uses `set -e` (every check reports independently) and always
#   exits 0 -- a SessionStart hook that exits non-zero can stall the session.

# Project root: SessionStart sets CLAUDE_PROJECT_DIR; fall back to the current dir.
ROOT="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$ROOT" 2>/dev/null || ROOT="$PWD"

echo "============================================"
echo " SESSION PREFLIGHT   $(date '+%Y-%m-%d %H:%M' 2>/dev/null)"
echo "============================================"

echo
echo "-- Git --"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
  echo "[info] branch: ${BRANCH:-unknown}"
  if [ -z "$(git status --porcelain 2>/dev/null)" ]; then
    echo "[ok]   working tree: clean"
  else
    echo "[warn] working tree: uncommitted changes:"
    git status --short 2>/dev/null | sed 's/^/         /'
  fi
  UPSTREAM="$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)"
  if [ -n "$UPSTREAM" ]; then
    AHEAD="$(git rev-list --count "$UPSTREAM..HEAD" 2>/dev/null)"
    BEHIND="$(git rev-list --count "HEAD..$UPSTREAM" 2>/dev/null)"
    echo "[info] vs $UPSTREAM (as of last fetch): ahead ${AHEAD:-0}, behind ${BEHIND:-0}"
  else
    echo "[info] no upstream tracking ref for ${BRANCH:-current branch}"
  fi
else
  echo "[info] not a git repository (orientation only)"
fi

echo
echo "-- HANDOFF --"
if [ -f HANDOFF.md ]; then
  NEXT="$(grep -i -m1 -A 6 'immediate next step' HANDOFF.md 2>/dev/null)"
  if [ -n "$NEXT" ]; then
    echo "next step:"
    echo "$NEXT" | sed 's/^/   /'
  else
    echo "[info] 'Immediate next step' heading not found -- last 12 lines:"
    tail -n 12 HANDOFF.md 2>/dev/null | sed 's/^/   /'
  fi
  STATE="$(grep -i -m1 -A 4 'current state' HANDOFF.md 2>/dev/null)"
  if [ -n "$STATE" ]; then
    echo "current state:"
    echo "$STATE" | sed 's/^/   /'
  fi
else
  echo "[info] HANDOFF.md not found (run starts clean)"
fi

echo
echo "-- Feature ledger (unproven surface) --"
if [ -f feature_list.json ]; then
  if command -v node >/dev/null 2>&1; then
    node -e '
      try {
        const d = JSON.parse(require("fs").readFileSync("feature_list.json","utf8"));
        const f = Array.isArray(d.features) ? d.features : [];
        const green = f.filter(x => x.passes === true).length;
        const red = f.filter(x => x.passes !== true);
        console.log("   verified: " + green + " | unproven: " + red.length);
        if (red.length) {
          console.log("   unproven:");
          red.forEach(x => console.log("     - " + (x.id || "?") + ": " + (x.title || "")));
        }
      } catch (e) {
        console.log("   feature_list.json present but unreadable");
      }
    ' 2>/dev/null || echo "   feature_list.json present but unreadable"
  else
    echo "   feature_list.json present -- install Node to summarize unproven rows"
  fi
else
  echo "[info] feature_list.json not found (run starts clean)"
fi

echo
echo "-- Env files (presence only; contents never read) --"
for f in .env .env.local; do
  if [ -f "$f" ]; then echo "[ok]   $f present"; else echo "[info] $f not present"; fi
done

echo
echo "-- Tooling --"
echo "   node: $(node --version 2>/dev/null || echo 'not found')"
if [ -f pnpm-lock.yaml ]; then
  echo "   package manager: pnpm $(pnpm --version 2>/dev/null || echo '(not installed)')"
elif [ -f yarn.lock ]; then
  echo "   package manager: yarn $(yarn --version 2>/dev/null || echo '(not installed)')"
elif [ -f package-lock.json ]; then
  echo "   package manager: npm $(npm --version 2>/dev/null || echo '(not installed)')"
else
  echo "   package manager: none detected (no lockfile)"
fi

echo
echo "============================================"
echo " Preflight complete (read-only; no secrets printed)."
echo "============================================"

exit 0
