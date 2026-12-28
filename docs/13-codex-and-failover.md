# 13. Using OpenAI Codex, and switching agents when one hits its limit

*As of December 2026. Command-line flags change; check `claude --help` and `codex --help`.*

The workflow does not depend on Claude Code specifically. Everything an agent needs to continue is **on disk**:

| What | Where |
|---|---|
| standing rules | `CLAUDE.md` (Claude Code) and `AGENTS.md` (Codex); same content |
| skills | `.claude/skills/` and `.agents/skills/`, from the same LeanAutoformalizationSkills checkout |
| progress | git commits, `source/status.md` |
| decisions and patches | `source/decisions.md`, `source/patch_log.md` |
| frozen statements | `anchors.toml`, the anchor library |
| finished theorems | `source/milestone_<thm>.md` |

So any agent that reads the rules and the status can pick up where the other stopped. And Lean's kernel, not the agent, decides whether a proof is correct, so mixing agents does not weaken the result.

## 13.1 Set up Codex for the same project (once)

1. **Install the Codex CLI and log in** (see <https://developers.openai.com/codex/cli> for the current command):
   ```bash
   npm install -g @openai/codex
   codex --version
   codex            # first run: log in with your ChatGPT/OpenAI account, then exit
   ```
2. **Install the skills for Codex** in your project (same checkout, different target):
   ```bash
   cd $ROOT/paperxlean
   python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent codex --project . --dry-run
   python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent codex --project .
   ls .agents/skills
   ```
3. **Give Codex the standing rules.** Codex reads `AGENTS.md` in the project root. Copy [`templates/AGENTS.md`](../templates/AGENTS.md) into the project. It tells Codex to follow `CLAUDE.md`, so there is only one rulebook to maintain, and it adds the few Codex-specific points.
4. **Pick the model, for this project only.** Create `.codex/config.toml` in the project folder (template: [`templates/codex/config.toml`](../templates/codex/config.toml)) (Codex reads it only for trusted projects, and it overrides `~/.codex/config.toml`):
   ```toml
   model = "gpt-6.2-sol"            # the everyday strong model; Astra is the top tier
   model_reasoning_effort = "high"  # proofs need it; use "medium" to stretch the allowance
   ```
   Restart Codex to pick it up; its header shows the model. Inside a session, `/model` changes it temporarily.
5. **Permissions: no prompts, still sandboxed.** Add to the project `.codex/config.toml`:
   ```toml
   approval_policy = "never"          # never stop to ask
   sandbox_mode = "workspace-write"   # edit and build inside the project only
   [sandbox_workspace_write]
   network_access = false
   ```
   In this sandbox `.git` is read-only, so committing needs an allow rule. Create `.codex/rules/<project>.rules` with `prefix_rule(pattern = ["git", ["status","diff","log","show","add","commit","rev-parse","ls-files","mv","stash"]], decision = "allow")` and the same for `["lake", ["build","env","exe"]]` and the anchor checker. Allowed commands run without asking; anything else that would leave the sandbox is refused, not asked, and the agent works around it. Rules match only simple commands, so `AGENTS.md` tells Codex to run git and lake as plain single commands (no PowerShell pipelines or `;` chains). Lake needs network access once, for `lake exe cache get`; do that yourself before handing over.

## 13.2 Manual switching (simplest)

When Claude Code shows `You've hit your 5-hour limit · resets 9:50am`:

1. In Claude Code choose **Exit and stop tasks** (or type `/exit`). Make sure no Claude Code window is still running in that folder. **Two agents must never work in the same folder at the same time.**
2. Open a terminal in the project and start Codex:
   ```bash
   cd $ROOT/paperxlean
   codex
   ```
3. Paste the **handover prompt** ([PROMPTS.md, prompt 11](../prompts/PROMPTS.md)). Codex reads `AGENTS.md`, `source/status.md`, `git log` and `git status`, keeps what builds, commits, and continues the campaign.
4. When Codex hits its own limit, exit it and do the same in the other direction with `claude --continue`.

The handover is clean because each agent commits after every green build. The only thing lost is uncommitted work in progress, and the handover prompt tells the agent to check that first.

### Start with the prompt already given

An interactive agent waits for your first message. To start it working immediately, put the handover prompt in `.codex/handover.txt` (template: [`templates/handover.txt`](../templates/handover.txt)) and use [`scripts/go.sh`](../scripts/go.sh):
```bash
bash scripts/go.sh codex     # fresh Codex session, starts working at once
bash scripts/go.sh claude    # continues the last Claude Code session, starts working at once
```

## 13.3 Automatic relay

[`scripts/relay.sh`](../scripts/relay.sh) does the switching for you. It runs the agents **one at a time**, in non-interactive mode:

```
loop until a new milestone file appears:
    run the current agent with the handover prompt
    if its output says "usage limit" / "rate limit" / 429:
        switch to the other agent
        if both are limited: sleep, then retry
    else (it ended its turn normally):
        run it again with "continue"
```

Run it from the project folder:

```bash
cp ../paper-to-lean/scripts/relay.sh scripts/
bash scripts/relay.sh                 # Windows: in Git Bash
```

Settings at the top of the script: which agent starts, sleep times, and the exact commands for each agent. Logs go to `source/relay.log`; one line per switch. Full guide to both modes, new campaigns and the log: [14-interactive-or-relay.md](14-interactive-or-relay.md).

**Limits of the relay:**
- **Workers:** Claude Code runs parallel worker subagents inside one session. Codex may handle workers differently (sequentially, or through its own mechanism). Progress continues either way, but speed differs.
- **In-flight work:** a worker that dies on a usage limit loses its uncommitted work. The handover prompt makes the next agent salvage what builds.
- **Non-interactive mode** cannot ask you anything. `CLAUDE.md` already tells the agent to decide and log, and to stop only at milestones or on a real blocker (`source/blocker.md`), which the relay also treats as a stop.
- **Watch the first switch.** Run the relay while you are around for the first handover, and check `git log` and `source/status.md` after it.

## 13.4 What changes in the rules

`CLAUDE.md` mentions Claude models ("Orchestrator: Opus"). With Codex or Gemini, read that section as "the strongest available model of the agent that is running". `templates/AGENTS.md` says so explicitly for Codex. Everything else (patching, audits, layers, sealing, milestones) is agent-neutral.

Record which agent did what: the handover prompt asks each agent to add `(agent: claude)`, `(agent: codex)` or `(agent: gemini)` to its commit messages and status entries. That makes the history auditable if something looks odd later.
