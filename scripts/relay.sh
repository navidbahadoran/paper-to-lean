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
SLEEP_ALL_LIMITED=1800        # fallback wait (s) when every agent is limited and no reset time was found
SLEEP_MAX=21600               # never wait longer than this (6 h) for a reset
CODEX_RESUME="${CODEX_RESUME:-1}"  # 1: after Codex has run once in this relay, resume its session instead of starting fresh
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
  "Bash(cd:*)" "Bash(echo:*)" "Bash(printf:*)" "Bash(sort:*)" "Bash(uniq:*)" "Bash(diff:*)" "Bash(touch:*)" "PowerShell" \
  "Bash(bash scripts/audit.sh:*)" "mcp__lean-lsp" "WebFetch(domain:loogle.lean-lang.org)" "WebFetch(domain:leansearch.net)" "--")
# Codex: non-interactive exec; approvals and sandbox come from the project .codex/config.toml.
# After its first run in this relay, Codex resumes its own last session (`codex exec resume --last`),
# so it does not re-read the rules and the status from scratch each time. Run no other Codex session
# on this computer while the relay runs: --last means the most recent Codex session.
CODEX_CMD=(codex exec)
[ -n "$CODEX_MODEL" ] && CODEX_CMD+=(-m "$CODEX_MODEL")
CODEX_RESUME_CMD=("${CODEX_CMD[@]}" resume --last)
codex_started=0
# Gemini (Antigravity CLI): headless print mode. --mode=auto approves workspace edits and runs commands
# in the terminal sandbox; commands it may not run are skipped with a notice (see "soft-denied" below).
GEMINI_CMD=(agy --mode=auto)   # options first: agy reads the argument right after -p as the prompt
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

# Reset time in a usage-limit message, as seconds since the epoch; empty if none is found.
# Understands "resets 1:50pm", "resets at 3pm", "try again at 4:05 PM", "try again in 2h 13m",
# "try again in 45 minutes". Uses GNU date (Git Bash, Linux).
reset_epoch() {  # $1 = output file
  local now t h m; now=$(date +%s)
  t=$(grep -Eio '(resets( at)?|try again at) [0-9]{1,2}(:[0-9]{2})? ?(am|pm)?' "$1" | tail -n 1 \
      | grep -Eio '[0-9]{1,2}(:[0-9]{2})? ?(am|pm)?$')
  if [ -n "$t" ]; then
    t=$(date -d "today $t" +%s 2>/dev/null) || t=""
    [ -n "$t" ] && [ "$t" -le "$now" ] && t=$((t + 86400))
    echo "$t"; return
  fi
  t=$(grep -Eio 'try again in [0-9]+ ?h(ours?)?( [0-9]+ ?m(in(utes?)?)?)?|try again in [0-9]+ ?m(in(utes?)?)?' "$1" | tail -n 1)
  [ -z "$t" ] && return
  h=$(echo "$t" | grep -Eo '[0-9]+ ?h' | grep -Eo '[0-9]+'); m=$(echo "$t" | grep -Eo '[0-9]+ ?m' | grep -Eo '[0-9]+')
  echo $((now + ${h:-0} * 3600 + ${m:-0} * 60))
}

run_agent() {  # $1 = agent; prints output to a temp file, returns its path
  local agent="$1" out; out=$(mktemp)
  local prompt="${HANDOVER_PROMPT//@AGENT@/$agent}"
  case "$agent" in
    claude) "${CLAUDE_CMD[@]}" "$prompt" </dev/null >"$out" 2>&1 ;;
    codex)  if [ "$CODEX_RESUME" = 1 ] && [ "$codex_started" = 1 ]; then
              "${CODEX_RESUME_CMD[@]}" "$prompt" </dev/null >"$out" 2>&1
            else
              "${CODEX_CMD[@]}" "$prompt" </dev/null >"$out" 2>&1
            fi ;;
    gemini) "${GEMINI_CMD[@]}" -p "$prompt" </dev/null >"$out" 2>&1 ;;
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
declare -A limited; declare -A resets; for a in "${ACTIVE[@]}"; do limited[$a]=0; resets[$a]=""; done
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
  [ "$agent" = codex ] && codex_started=1

  if [ "$(milestones)" -gt "$start_count" ]; then log "new milestone written: stopping"; rm -f "$out"; exit 0; fi
  if grep -Eiq "$FATAL_PATTERN" "$out"; then
    log "$agent could not start (see the lines above): stopping the relay"; rm -f "$out"; exit 1
  fi
  if grep -Eiq "$DENIED_PATTERN" "$out"; then
    log "$agent: some commands were refused by its permission policy (see the lines above)"
  fi
  if grep -Eiq "$LIMIT_PATTERN" "$out"; then
    resets[$agent]=$(reset_epoch "$out")
    log "$agent hit its usage limit${resets[$agent]:+ (resets $(date -d @"${resets[$agent]}" '+%H:%M'))}"
    limited[$agent]=1
    if all_limited; then
      # Wait for the earliest known reset (plus 2 minutes), or the fallback if none was found.
      wake=""; for a in "${ACTIVE[@]}"; do
        r="${resets[$a]}"; [ -n "$r" ] && { [ -z "$wake" ] || [ "$r" -lt "$wake" ]; } && wake=$r
      done
      if [ -n "$wake" ]; then wait_s=$(( wake - $(date +%s) + 120 )); else wait_s=$SLEEP_ALL_LIMITED; fi
      [ "$wait_s" -lt 60 ] && wait_s=60; [ "$wait_s" -gt "$SLEEP_MAX" ] && wait_s=$SLEEP_MAX
      log "all agents limited: sleeping ${wait_s}s"
      sleep "$wait_s"
      for a in "${ACTIVE[@]}"; do limited[$a]=0; resets[$a]=""; done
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
