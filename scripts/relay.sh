#!/usr/bin/env bash
# relay.sh — run Claude Code and OpenAI Codex in turn on one Lean project, switching agents
# when one hits its usage limit, until a new milestone file appears.
#
# Run from the project root (Git Bash on Windows):   bash scripts/relay.sh
# Stop at any time with Ctrl+C. Never run an agent by hand in this folder while the relay runs.
# As of December 2026: check `claude --help` and `codex --help` if a command below fails.

set -u

# ----------------------------------------------------------------------------- settings
START_AGENT="${START_AGENT:-claude}"   # claude | codex  (override: START_AGENT=codex bash scripts/relay.sh)
SLEEP_BOTH_LIMITED=1800       # seconds to wait when both agents are rate-limited
SLEEP_BETWEEN_RUNS=20         # seconds between runs
MAX_RUNS=200                  # safety cap
LOG="source/relay.log"

# Non-interactive commands. The prompt is passed as the last argument.
# Claude Code: print mode, continue the most recent session in this folder.
CLAUDE_CMD=(claude -p --continue --model opus --allowedTools "Read" "Edit" "Write" "Glob" "Grep" "Task" "TodoWrite" \
  "Bash(lake:*)" "Bash(git:*)" "Bash(python:*)" "Bash(python3:*)" "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" \
  "Bash(tail:*)" "Bash(grep:*)" "Bash(find:*)" "Bash(sed:*)" "Bash(wc:*)" "Bash(mkdir:*)" "Bash(cp:*)" "Bash(mv:*)" \
  "Bash(cd:*)" "Bash(echo:*)" "Bash(printf:*)" "Bash(sort:*)" "Bash(uniq:*)" "Bash(diff:*)" "Bash(touch:*)" "PowerShell" "--")
# Codex: non-interactive exec with workspace write access.
CODEX_CMD=(codex exec)   # approvals and sandbox come from the project .codex/config.toml

HANDOVER_PROMPT='Handover per CLAUDE.md (Codex: per AGENTS.md). Read source/status.md, git log --oneline -15 and git status. Uncommitted files are interrupted work from the previous agent: keep what builds, discard broken partial files, commit. Then continue the current campaign toward its milestone with at most 2 parallel workers. Tag commits with "(agent: @AGENT@)". Before you stop for any reason, commit everything that builds and update source/status.md.'

# Output that means the command itself is broken (bad flags, not logged in): stop instead of looping.
FATAL_PATTERN='was read as a value of|stopped before granting tools|unknown option|unexpected argument|Please run /login|not logged in'
LIMIT_PATTERN='usage limit|rate_limit|rate limit exceeded|hit your [0-9a-z-]* *limit|HTTP 429|status 429|Too Many Requests|quota exceeded'

# ----------------------------------------------------------------------------- helpers
log() { printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$LOG"; }
milestones() { ls source/milestone_*.md 2>/dev/null | wc -l; }
other() { [ "$1" = claude ] && echo codex || echo claude; }

run_agent() {  # $1 = agent; prints output to a temp file, returns its path
  local agent="$1" out; out=$(mktemp)
  local prompt="${HANDOVER_PROMPT//@AGENT@/$agent}"
  if [ "$agent" = claude ]; then
    "${CLAUDE_CMD[@]}" "$prompt" </dev/null >"$out" 2>&1
  else
    "${CODEX_CMD[@]}" "$prompt" </dev/null >"$out" 2>&1
  fi
  echo "$out"
}

# ----------------------------------------------------------------------------- main loop
[ -f CLAUDE.md ] || { echo "Run from the project root (CLAUDE.md not found)."; exit 1; }
mkdir -p source
start_count=$(milestones)
agent="$START_AGENT"
limited_claude=0; limited_codex=0
log "relay start: agent=$agent, milestones=$start_count"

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
  if grep -Eiq "$LIMIT_PATTERN" "$out"; then
    log "$agent hit its usage limit"
    if [ "$agent" = claude ]; then limited_claude=1; else limited_codex=1; fi
    if [ $limited_claude = 1 ] && [ $limited_codex = 1 ]; then
      log "both agents limited: sleeping ${SLEEP_BOTH_LIMITED}s"
      sleep "$SLEEP_BOTH_LIMITED"
      limited_claude=0; limited_codex=0
    fi
    agent=$(other "$agent")
  else
    # normal end of turn: the same agent continues; its limit flag is cleared
    if [ "$agent" = claude ]; then limited_claude=0; else limited_codex=0; fi
  fi
  rm -f "$out"
  sleep "$SLEEP_BETWEEN_RUNS"
done
log "MAX_RUNS reached: stopping"
