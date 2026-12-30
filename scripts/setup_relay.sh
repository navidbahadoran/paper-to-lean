#!/usr/bin/env bash
# setup_relay.sh — add Codex (and optionally Gemini via the Antigravity CLI) and the relay to an existing
# paper-to-lean project, in one command.
#
# Run from YOUR PROJECT folder (not from the toolkit), in Git Bash (Windows) or Terminal:
#     bash ../paper-to-lean/scripts/setup_relay.sh
# It copies the files, installs the skills for Codex, and checks that the agents start.
# Safe to re-run: existing files are kept (it says so), except scripts/relay.sh and scripts/go.sh,
# which are updated to the toolkit's version.

set -u
KIT="$(cd "$(dirname "$0")/.." && pwd)"
PROJ="$(pwd)"
NAME="$(basename "$PROJ")"
ok()   { printf '  [ok]   %s\n' "$*"; }
skip() { printf '  [kept] %s (already there)\n' "$*"; }
bad()  { printf '  [!!]   %s\n' "$*"; FAIL=1; }
FAIL=0
copy_new() { if [ -e "$2" ]; then skip "$2"; else cp "$1" "$2" && ok "$2"; fi; }

echo "Toolkit: $KIT"
echo "Project: $PROJ"
[ -f "$PROJ/CLAUDE.md" ] || { echo "No CLAUDE.md here. Run this from your project folder (after Part B of GUIDE-2-RELAY.md)."; exit 1; }
[ "$PROJ" != "$KIT" ] || { echo "You are inside the toolkit. cd into your project folder first."; exit 1; }

echo; echo "1. Files"
mkdir -p scripts .codex/rules source
cp "$KIT/scripts/relay.sh" scripts/relay.sh && ok "scripts/relay.sh"
cp "$KIT/scripts/go.sh"    scripts/go.sh    && ok "scripts/go.sh"
cp "$KIT/scripts/campaign.sh" scripts/campaign.sh && ok "scripts/campaign.sh"
cp "$KIT/scripts/audit.sh" scripts/audit.sh && ok "scripts/audit.sh"
copy_new "$KIT/templates/AGENTS.md"                 AGENTS.md
copy_new "$KIT/templates/handover.txt"              .codex/handover.txt
mkdir -p .claude
copy_new "$KIT/templates/mcp.json"                  .mcp.json
copy_new "$KIT/templates/claude/settings.json"      .claude/settings.json
mkdir -p .agents
copy_new "$KIT/templates/mcp.json"                  .agents/mcp_config.json
copy_new "$KIT/templates/codex/config.toml"         .codex/config.toml
copy_new "$KIT/templates/codex/rules/project.rules" ".codex/rules/$NAME.rules"
for f in "$KIT"/templates/source/campaign_*.md; do copy_new "$f" "source/$(basename "$f")"; done
if grep -q "Commands in relay mode" CLAUDE.md; then skip "relay-mode section in CLAUDE.md"
else
  sed -n '/^## Commands in relay mode/,$p' "$KIT/templates/CLAUDE.md" >> CLAUDE.md && ok "appended relay-mode and campaign sections to CLAUDE.md"
fi
grep -Eqx "/?source/relay.log" .gitignore 2>/dev/null || { echo "source/relay.log" >> .gitignore; ok ".gitignore: source/relay.log"; }

echo; echo "2. Skills for Codex"
SK="$KIT/../LeanAutoformalizationSkills/scripts/install_skills.py"
PY=python; command -v python >/dev/null 2>&1 || PY=python3
if [ -d .agents/skills ]; then skip ".agents/skills"
elif [ -f "$SK" ]; then $PY "$SK" --agent codex --project . >/dev/null && ok ".agents/skills installed" || bad "skill install failed: run  $PY $SK --agent codex --project .  and read the error"
else bad "LeanAutoformalizationSkills not found next to the toolkit (GUIDE-2-RELAY.md, Step 8)"; fi

echo; echo "3. Agents"
command -v uvx >/dev/null 2>&1 && ok "uvx found (warm Lean checks via lean-lsp-mcp)" || printf '  [--]   uvx not found: agents fall back to cold `lake env lean` checks (install uv system-wide: docs/GUIDE-2-RELAY.md, Warm Lean checks)\n'
command -v claude >/dev/null 2>&1 && ok "claude found: $(claude --version 2>/dev/null | head -1)" || bad "claude not found (GUIDE-2-RELAY.md, Step 6)"
command -v codex  >/dev/null 2>&1 && ok "codex found: $(codex --version 2>/dev/null | head -1)"  || bad "codex not found: npm install -g @openai/codex, then run  codex  once to log in"
if command -v agy >/dev/null 2>&1; then
  ok "agy found (Gemini, optional): $(agy --version 2>/dev/null | head -1)"
  agy login --status >/dev/null 2>&1 && ok "agy signed in" || bad "agy not signed in: run  agy login"
else
  printf '  [--]   agy not found: Gemini is optional; the relay runs without it (docs/GUIDE-2-RELAY.md, Gemini)\n'
fi

echo; echo "4. Quick start test (each should print a short answer; takes ~30 s)"
if command -v claude >/dev/null 2>&1; then
  out=$(claude -p --model opus "Reply with the single word ready." </dev/null 2>&1 | tail -2)
  case "$out" in *ready*|*Ready*) ok "claude answers";; *) bad "claude: $out";; esac
fi
if command -v codex >/dev/null 2>&1; then
  out=$(codex exec "Reply with the single word ready." </dev/null 2>&1 | tail -3)
  case "$out" in *ready*|*Ready*) ok "codex answers";; *) bad "codex: $out  (first time? run  codex  here once, log in, and trust this folder)";; esac
fi
if command -v agy >/dev/null 2>&1; then
  out=$(agy --mode=auto -p "Reply with the single word ready." </dev/null 2>&1 | tail -3)
  case "$out" in *ready*|*Ready*) ok "gemini (agy) answers";; *) bad "agy: $out  (first time? run  agy  here once and trust this folder)";; esac
fi

echo
if [ $FAIL = 0 ]; then
  echo "Done. Next:"
  echo "  interactive:  bash scripts/go.sh claude     (or: codex, gemini)"
  echo "  unattended:   bash scripts/relay.sh         (order: AGENTS=\"claude codex gemini\" bash scripts/relay.sh)"
  echo "  watch:        tail -f source/relay.log      (Ctrl+C to stop watching; the relay keeps running)"
  echo "Then commit the new files:  git add AGENTS.md .codex scripts CLAUDE.md .gitignore source/campaign_*.md && git commit -m \"Add Codex and relay\""
else
  echo "Fix the [!!] lines above and run this script again."
fi
