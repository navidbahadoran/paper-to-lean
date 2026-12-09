#!/usr/bin/env bash
# campaign.sh — set the task the relay (or an agent) works on next.
#   bash scripts/campaign.sh statements    -> source/campaign_statements.md becomes the current campaign
#   bash scripts/campaign.sh thm1          -> source/campaign_thm1.md (create it first from campaign_theorem.md)
#   bash scripts/campaign.sh               -> show the current campaign
# It writes one pointer line at the top of source/status.md (replacing an older pointer).
cd "$(dirname "$0")/.." || exit 1
S=source/status.md; [ -f "$S" ] || printf '# Status\n' > "$S"
if [ -z "${1:-}" ]; then
  head -1 "$S" | grep -q 'CURRENT CAMPAIGN' && head -1 "$S" || echo "No campaign set. Usage: bash scripts/campaign.sh <name>"
  ls source/campaign_*.md 2>/dev/null | sed 's#source/campaign_\(.*\)\.md#  available: \1#' | grep -v TEMPLATE
  exit 0
fi
F="source/campaign_$1.md"
[ -f "$F" ] || { echo "$F not found. Create it, e.g.: cp source/campaign_theorem.md $F  and fill it in."; exit 1; }
if grep -qE '<[A-Za-z][^>]*>' "$F"; then
  echo "$F still has placeholders to fill in:"; grep -nE '<[A-Za-z][^>]*>' "$F" | head -5 | sed 's/^/  line /'; exit 1
fi
LINE="> **CURRENT CAMPAIGN: see $F**. This supersedes any \"next step\" below."
grep -v '^> \*\*CURRENT CAMPAIGN' "$S" | sed '/./,$!d' > "$S.tmp"
{ printf '%s\n\n' "$LINE"; cat "$S.tmp"; } > "$S"; rm -f "$S.tmp"
echo "Current campaign: $F"
echo "Start it:  bash scripts/relay.sh      (or by hand: bash scripts/go.sh claude | codex)"
