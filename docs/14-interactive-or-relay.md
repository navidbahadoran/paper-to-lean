# 14. Interactive or relay: two ways to run the agents

*As of December 2026. Command-line flags change; check `claude --help` and `codex --help`.*

**Step-by-step guides:** [GUIDE-1-INTERACTIVE.md](GUIDE-1-INTERACTIVE.md) and [GUIDE-2-RELAY.md](GUIDE-2-RELAY.md). This page is the background.

Both modes use the same project files (`CLAUDE.md`, `AGENTS.md`, `source/status.md`, git). You can switch between them at any time, but **only one agent may work in the folder at a time**.

| | Interactive | Relay (non-interactive) |
|---|---|---|
| Start | `bash scripts/go.sh claude` or `bash scripts/go.sh codex` | `bash scripts/relay.sh` |
| Agent can ask you | yes | no: it decides and logs, or writes `source/blocker.md` |
| Commands outside the allow list | you approve them | refused; the agent records them in `status.md` |
| Usage limit | you switch by hand (section 13.2) | switches to the other agent automatically |
| Stops | when you stop it | at a new `source/milestone_*.md`, at `source/blocker.md`, or on a startup error |
| Best for | setup, first theorem, anything needing your judgment | long proof campaigns while you are away |

## 14.1 One-time setup for both modes

From the project folder, after installing Codex (`npm install -g @openai/codex`) and opening it once there to log in and trust the folder:

```bash
bash ../paper-to-lean/scripts/setup_relay.sh
```

It copies `scripts/relay.sh`, `scripts/go.sh`, `AGENTS.md`, `.codex/config.toml`, `.codex/rules/<project>.rules`, `.codex/handover.txt` and `source/campaign_*.md` (ready-made campaigns), `scripts/campaign.sh`, appends the relay-mode sections to `CLAUDE.md`, installs the skills for Codex, and checks that both agents answer. Safe to re-run. Exact steps with expected output: [GUIDE-2-RELAY.md, Step 17](GUIDE-2-RELAY.md#step-17-add-codex-and-the-relay-one-command).

Manual equivalent (`$K` = this repo):

```bash
cp $K/templates/AGENTS.md .
mkdir -p .codex/rules scripts
cp $K/templates/codex/config.toml        .codex/config.toml
cp $K/templates/codex/rules/project.rules .codex/rules/<project>.rules
cp $K/templates/handover.txt             .codex/handover.txt
cp $K/scripts/relay.sh $K/scripts/go.sh  scripts/
lake exe cache get        # needs network once; agents run without it
```

Check the agents start:

```bash
claude -p "say ok" </dev/null
codex exec "say ok" </dev/null
agy -p "say ok" </dev/null          # only if you use Gemini
```

`CLAUDE.md` contains a "Commands in relay mode" section: one plain Bash command per call, no `timeout`, no `cd ... &&`, no PowerShell. This is what keeps non-interactive runs from being refused.

## 14.2 Interactive mode

```bash
bash scripts/go.sh claude   # continues the last Claude Code session, handover prompt already given
bash scripts/go.sh codex    # fresh Codex session, handover prompt already given
```

Watch it, answer questions, approve commands. To hand over: exit the agent (`/exit`), then start the other one with `go.sh`.

## 14.3 Relay mode

```bash
bash scripts/relay.sh                       # starts with Claude
START_AGENT=codex bash scripts/relay.sh     # starts with Codex
```

Windows: run in Git Bash. Each run gives the agent the same handover prompt ("read `status.md`, salvage uncommitted work, continue the campaign"). After a normal end of turn the same agent runs again; after a usage limit the other agent takes over; if both are limited the relay sleeps 30 min. Settings (sleep times, run cap, allowed tools) are at the top of `relay.sh`.

### Watching it

In a second window:

```bash
tail -f source/relay.log            # follows forever; Ctrl+C returns to the prompt
tail -n 30 source/relay.log         # last lines, returns at once
git log --oneline -10               # what was committed
```

`tail -f` does **not** exit when the relay stops; it keeps waiting for new lines. Press Ctrl+C. (On Linux/macOS `tail -f --pid=$(pgrep -f relay.sh) source/relay.log` exits with the relay; Git Bash's `tail` may not support `--pid`.)

### Stopping

Ctrl+C in the relay window. The handover prompt makes the next agent salvage uncommitted work, so stopping mid-run loses at most the work in flight.

## 14.4 Giving the relay a new task (a campaign)

The relay always sends the same handover prompt, so you change the task **on disk**, not in the prompt:

1. Copy a ready-made campaign (`source/campaign_statements.md`, `campaign_depgraph.md`, `campaign_theorem.md`, `campaign_rebase.md`) or `campaign_TEMPLATE.md` to `source/campaign_<name>.md` and fill it in.
2. `bash scripts/campaign.sh <name>` (it writes the pointer at the top of `source/status.md`, and refuses if a `<…>` placeholder is left).
3. Start the relay. It stops when the campaign's `milestone_<name>.md` appears; restart it for the next campaign.

Example: after the author revises the paper, a *rebase* campaign. The new snapshot replaces `source/<paper>_frozen.tex`; the agent remaps the anchors to the new labels, proves a bridge lemma (new assumptions ⇒ the hypotheses the sealed proofs used), adds versioned anchors (`thm_x_v2`) as corollaries of the sealed theorems, and writes a patch instead of weakening any statement that does not follow.

## 14.5 Reading the relay log

| Log line | Meaning | Fix |
|---|---|---|
| `... was read as a value of --allowedTools` | the prompt was swallowed by the tool list | the tool list must end with `"--"` (current `relay.sh` does) |
| `<agent> hit its usage limit` | normal | relay switches agents |
| `all agents limited: sleeping` | normal | waits, then retries |
| `new milestone written: stopping` | campaign finished | read `source/milestone_*.md`, start the next campaign |
| `source/blocker.md exists` | the agent needs you | read it, answer in `decisions.md`, delete it, restart |
| `<agent> could not start` | bad flags or not logged in | run the agent by hand once (`claude`, `codex`, `agy`) and fix login or flags |
| the agent keeps saying a command was refused | the command is not allow-listed | add it to `CLAUDE_CMD` in `relay.sh` (Claude) or `.codex/rules/` (Codex), or tell the agent the allowed form |
