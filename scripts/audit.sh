#!/usr/bin/env bash
# audit.sh — independent statement audit by a second model family (OpenAI Codex, read-only).
# Used by Claude for statements it wrote, so that the auditor is not the same kind of model as the author.
#
#   bash scripts/audit.sh <anchor .lean file> <\label of the result in the paper>
#   e.g. bash scripts/audit.sh PaperXAnchor/Recovery.lean thm:recovery
#
# Prints the auditor's report. Its last line is "VERDICT: PASS" or "VERDICT: FAIL".
# Exit status: 0 PASS, 1 FAIL, 2 audit not available (no codex, or no verdict line).

set -u
[ $# -eq 2 ] || { echo "usage: bash scripts/audit.sh <anchor .lean file> <label>"; exit 2; }
file="$1"; label="$2"
[ -f "$file" ] || { echo "AUDIT-UNAVAILABLE: $file not found"; exit 2; }
command -v codex >/dev/null 2>&1 || { echo "AUDIT-UNAVAILABLE: codex not installed"; exit 2; }
tex=$(sed -n 's/^source *= *"\(.*\)"/\1/p' anchors.toml 2>/dev/null | head -n 1)
[ -n "$tex" ] && [ -f "$tex" ] || { echo "AUDIT-UNAVAILABLE: [meta] source in anchors.toml not found"; exit 2; }

prompt="You are an independent auditor. Use the lean-statement-audit skill (in .agents/skills). \
Compare the Lean statement in $file with the result labelled $label in $tex: hypotheses, quantifiers, \
definitions it relies on, and conclusion. Read only those files and the Lean definitions they use; \
do not read source/status.md, source/decisions.md or any proof. Change no file. \
Report every mismatch with the exact Lean and LaTeX text. \
End with exactly one line: VERDICT: PASS or VERDICT: FAIL."

out=$(codex exec -s read-only "$prompt" </dev/null 2>&1)
printf '%s\n' "$out"
v=$(printf '%s\n' "$out" | grep -Eo 'VERDICT: (PASS|FAIL)' | tail -n 1)
case "$v" in
  "VERDICT: PASS") exit 0 ;;
  "VERDICT: FAIL") exit 1 ;;
  *) echo "AUDIT-UNAVAILABLE: no verdict line (usage limit or error above)"; exit 2 ;;
esac
