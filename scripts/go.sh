#!/usr/bin/env bash
# Start an agent in this project and give it the handover prompt immediately.
#   bash scripts/go.sh codex    -> fresh Codex session (uses .codex/config.toml)
#   bash scripts/go.sh claude   -> continue the last Claude Code session
cd "$(dirname "$0")/.." || exit 1
P="$(cat .codex/handover.txt)"
case "${1:-codex}" in
  codex)  exec codex "$P" ;;
  claude) P="${P//agent: codex/agent: claude}"; P="${P//AGENTS.md/CLAUDE.md}"
          if command -v winpty >/dev/null 2>&1; then exec winpty claude --continue "$P"; else exec claude --continue "$P"; fi ;;
  *) echo "usage: bash scripts/go.sh [codex|claude]"; exit 1 ;;
esac
