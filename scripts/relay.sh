#!/usr/bin/env bash
# relay.sh — run Claude Code, OpenAI Codex and (optionally) Google Antigravity CLI in turn on one
# Lean project, switching agents when one hits its usage limit, until a new milestone file appears.
#
# Run from the project root (Git Bash on Windows):   bash scripts/relay.sh
# Stop at any time with Ctrl+C. Never run an agent by hand in this folder while the relay runs.
# Gemini runs through the Antigravity CLI (`agy`), which replaced Gemini CLI for Google AI Pro and
# Ultra accounts on 18 June 2026. It is used only if `agy` is installed and signed in.
# As of December 2026: check `claude --help`, `codex --help` and `agy --help` if a command below fails.

set -u

# ----------------------------------------------------------------------------- settings
AGENTS="${AGENTS:-claude codex gemini}"   # rotation order (override: AGENTS="codex claude" bash scripts/relay.sh)
START_AGENT="${START_AGENT:-}"            # first agent; default: the first one in AGENTS
SLEEP_ALL_LIMITED=1800        # seconds to wait when every agent is rate-limited
SLEEP_BETWEEN_RUNS=20         # seconds between runs
MAX_RUNS=200                  # safety cap
LOG="source/relay.log"
# Models (empty = the agent's own default or config file). Override per run, e.g.
#   CLAUDE_MODEL=sonnet CODEX_MODEL=<id from: codex --help> GEMINI_MODEL=<id from: agy models> bash scripts/relay.sh
CLAUDE_MODEL="${CLAUDE_MODEL:-opus}"
CODEX_MODEL="${CODEX_MODEL:-}"
GEMINI_MODEL="${GEMINI_MODEL:-}"

# Non-interactive commands. The prompt is passed as the last argument.
# Claude Code: print mode, continue the most recent session in this folder.
CLAUDE_CMD=(claude -p --continue --model "$CLAUDE_MODEL" --allowedTools "Read" "Edit" "Write" "Glob" "Grep" "Task" "TodoWrite" \
  "Bash(lake:*)" "Bash(git:*)" "Bash(python:*)" "Bash(python3:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" \
  "Bash(tail:*)" "Bash(grep:*)" "Bash(find:*)" "Bash(sed:*)" "Bash(wc:*)" "Bash(mkdir:*)" "Bash(cp:*)" "Bash(mv:*)" \
  "Bash(cd:*)" "Bash(echo:*)" "Bash(printf:*)" "Bash(sort:*)" "Bash(uniq:*)" "Bash(diff:*)" "Bash(touch:*)" "PowerShell" "--")
# Codex: non-interactive exec; approvals and sandbox come from the project .codex/config.toml.
CODEX_CMD=(codex exec)
[ -n "$CODEX_MODEL" ] && CODEX_CMD+=(-m "$CODEX_MODEL")
# Gemini (Antigravity CLI): headless print mode. --mode=auto approves workspace edits and runs commands
# in the terminal sandbox; commands it may not run are skipped with a notice (see "soft-denied" below).
GEMINI_CMD=(agy -p --mode=auto)
[ -n "$GEMINI_MODEL" ] && GEMINI_CMD+=(--model "$GEMINI_MODEL")

HANDOVER_PROMPT='Handover per CLAUDE.md (Codex and Gemini: per AGENTS.md). Read source/status.md, git log --oneline -15 and git status. Uncommitted files are interrupted work from the previous agent: keep what builds, discard broken partial files, commit. Then continue the current campaign toward its milestone with at most 2 parallel workers. Tag commits with "(agent: @AGENT@)". Before you stop for any reason, commit everything that builds and update source/status.md.'

# Output that means the command itself is broken (bad flags, not logged in): stop instead of looping.
FATAL_PATTERN='was read as a value of|stopped before granting tools|unknown option|unknown flag|unexpected argument|Please run /login|not logged in|agy login|not signed in'
LIMIT_PATTERN='usage limit|rate_limit|rate limit exceeded|hit your [0-9a-z-]* *limit|HTTP 429|status 429|Too Many Requests|quota exceeded|RESOURCE_EXHAUSTED|exceeded your current quota'
DENIED_PATTERN='soft-denied|permission denied by policy'

# ----------------------------------------------------------------------------- helpers
log() { printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$LOG"; }
milestones() { ls source/milestone_*.md 2>/dev/null | wc -l; }
binary() { case "$1" in claude) echo claude;; codex) echo codex;; gemini) echo agy;; esac; }

run_agent() {  # $1 = agent; prints output to a temp file, returns its path
  local agent="$1" out; out=$(mktemp)
  local prompt="${HANDOVER_PROMPT//@AGENT@/$agent}"
  case "$agent" in
    claude) "${CLAUDE_CMD[@]}" "$prompt" </dev/null >"$out" 2>&1 ;;
    codex)  "${CODEX_CMD[@]}"  "$prompt" </dev/null >"$out" 2>&1 ;;
    gemini) "${GEMINI_CMD[@]}" "$prompt" </dev/null >"$out" 2>&1 ;;
  esac
  echo "$out"
}

# ----------------------------------------------------------------------------- setup
[ -f CLAUDE.md ] || { echo "Run from the project root (CLAUDE.md not found)."; exit 1; }
mkdir -p source
ACTIVE=()
for a in $AGENTS; do
  case "$a" in claude|codex|gemini) ;; *) echo "Unknown agent '$a' in AGENTS (use claude, codex, gemini)."; exit 1;; esac
  if command -v "$(binary "$a")" >/dev/null 2>&1; then ACTIVE+=("$a")
  else log "$a: $(binary "$a") not found, left out of the rotation"; fi
done
[ ${#ACTIVE[@]} -gt 0 ] || { log "no agent available: stopping"; exit 1; }
next() {  # agent after $1 in the rotation
  local i; for i in "${!ACTIVE[@]}"; do
    [ "${ACTIVE[$i]}" = "$1" ] && { echo "${ACTIVE[$(( (i + 1) % ${#ACTIVE[@]} ))]}"; return; }
  done; echo "${ACTIVE[0]}"
}
declare -A limited; for a in "${ACTIVE[@]}"; do limited[$a]=0; done
all_limited() { local a; for a in "${ACTIVE[@]}"; do [ "${limited[$a]}" = 1 ] || return 1; done; return 0; }

start_count=$(milestones)
agent="${START_AGENT:-${ACTIVE[0]}}"
[ -n "${limited[$agent]+x}" ] || { echo "START_AGENT=$agent is not in the rotation (${ACTIVE[*]})."; exit 1; }
log "relay start: rotation=${ACTIVE[*]}, first=$agent, milestones=$start_count, models: claude=$CLAUDE_MODEL codex=${CODEX_MODEL:-config} gemini=${GEMINI_MODEL:-default}"

# ----------------------------------------------------------------------------- main loop
for ((run = 1; run <= MAX_RUNS; run++)); do
  if [ -f source/blocker.md ]; then log "source/blocker.md exists: stopping for the author"; exit 0; fi
  if [ "$(milestones)" -gt "$start_count" ]; then log "new milestone written: stopping"; exit 0; fi

  log "run $run: $agent"
  out=$(run_agent "$agent")
  tail -n 5 "$out" >>"$LOG"

  if [ "$(milestones)" -gt "$start_count" ]; then log "new milestone written: stopping"; rm -f "$out"; exit 0; fi
  if grep -Eiq "$FATAL_PATTERN" "$out"; then
    log "$agent could not start (see the lines above): stopping the relay"; rm -f "$out"; exit 1
  fi
  if grep -Eiq "$DENIED_PATTERN" "$out"; then
    log "$agent: some commands were refused by its permission policy (see the lines above)"
  fi
  if grep -Eiq "$LIMIT_PATTERN" "$out"; then
    log "$agent hit its usage limit"
    limited[$agent]=1
    if all_limited; then
      log "all agents limited: sleeping ${SLEEP_ALL_LIMITED}s"
      sleep "$SLEEP_ALL_LIMITED"
      for a in "${ACTIVE[@]}"; do limited[$a]=0; done
    fi
    agent=$(next "$agent")
    while [ "${limited[$agent]}" = 1 ]; do agent=$(next "$agent"); done
  else
    limited[$agent]=0   # normal end of turn: the same agent continues
  fi
  rm -f "$out"
  sleep "$SLEEP_BETWEEN_RUNS"
done
log "MAX_RUNS reached: stopping"
