#!/usr/bin/env bash
# Start one agent interactively in this project and give it the handover prompt immediately.
#   bash scripts/go.sh codex    -> fresh Codex session (uses .codex/config.toml)
#   bash scripts/go.sh claude   -> continue the last Claude Code session
#   bash scripts/go.sh gemini   -> fresh Gemini session (Antigravity CLI, agy)
# Model (optional): CLAUDE_MODEL / CODEX_MODEL / GEMINI_MODEL, as in scripts/relay.sh, e.g.
#   CLAUDE_MODEL=sonnet bash scripts/go.sh claude
cd "$(dirname "$0")/.." || exit 1
P="$(cat .codex/handover.txt)"
case "${1:-codex}" in
  codex)  M=(); [ -n "${CODEX_MODEL:-}" ] && M=(-m "$CODEX_MODEL")
          # Git Bash on Windows: Codex's screen needs winpty, and winpty needs the native codex.exe
          # (not the npm codex.cmd wrapper, which can mangle quotes in the prompt).
          if [ -n "${MSYSTEM:-}" ] && command -v winpty >/dev/null 2>&1; then
            X=$(ls "$(cygpath -u "$(npm prefix -g 2>/dev/null)")"/node_modules/@openai/codex/node_modules/@openai/codex-win32-*/vendor/*/bin/codex.exe 2>/dev/null | head -n 1)
            [ -n "$X" ] && exec winpty "$X" "${M[@]}" "$P"
          fi
          exec codex "${M[@]}" "$P" ;;
  claude) P="${P//agent: codex/agent: claude}"; P="${P//AGENTS.md/CLAUDE.md}"
          M=(--model "${CLAUDE_MODEL:-opus}")
          if command -v winpty >/dev/null 2>&1; then exec winpty claude --continue "${M[@]}" "$P"; else exec claude --continue "${M[@]}" "$P"; fi ;;
  gemini) P="${P//agent: codex/agent: gemini}"; M=(); [ -n "${GEMINI_MODEL:-}" ] && M=(--model "$GEMINI_MODEL")
          exec agy "${M[@]}" -i "$P" ;;
  *) echo "usage: bash scripts/go.sh [codex|claude|gemini]"; exit 1 ;;
esac
