# Models, plans and permissions

> **As of December 2026.** Model names and plan limits change. If a name below is refused, list what your account offers: `/model` in Claude Code, `codex --help`, `agy models`.

The install steps are in the guides (Part A of [GUIDE-1](../GUIDE-1-INTERACTIVE.md) or [GUIDE-2](../GUIDE-2-RELAY.md)). This page explains the choices behind them.

## The roles need different strength

| Role | Recommended | Why |
|---|---|---|
| **Orchestrator** (the main session) | **Claude Opus** (Opus 5.6, `claude-opus-5-6`; `/model opus` selects it from Claude Code 2.1.354) | reads the paper, designs statements, judges whether a proof step is wrong and how to patch it. This needs the strongest everyday reasoning |
| **Workers** (subagents) | **Opus** for hard mathematical nodes (concentration inequalities, delicate limits); **Sonnet** for routine Lean writing, refactors and builds | Sonnet is cheaper and fast for mechanical work |
| **Auditors** | **Opus** | they must catch subtle mismatches in quantifiers and hypotheses |

**Top-tier models** (for example Claude Fable) are stronger but use much more of your allowance. Opus is usually enough for a full research paper. Use a top-tier model only if Opus repeatedly fails on a specific node, and only for that node.

The orchestrator choice is also written into `CLAUDE.md`, so workers follow it (see [standing-rules.md](standing-rules.md)).

## Models per agent

| Agent | Recommended | Where it is set |
|---|---|---|
| Claude Code | Opus 5.6 (`claude-opus-5-6`) | `/model opus` interactively; `CLAUDE_MODEL=` for the relay |
| Codex | GPT-6.2 Sol (`gpt-6.2-sol`), reasoning effort `high` | `.codex/config.toml` in the project, or `CODEX_MODEL=` |
| Gemini (Antigravity CLI `agy`, optional) | Gemini 4 Carbon (`gemini-4-carbon-high`) | `GEMINI_MODEL=` |

Codex and Gemini read `CLAUDE.md` through `AGENTS.md`; where it names Claude models they use "the strongest available model of the agent that is running".

**Auditors from a second model family.** A statement written by Claude is audited by Codex with `bash scripts/audit.sh <anchor file> <label>` (read-only; it ends with `VERDICT: PASS` or `VERDICT: FAIL`). If Codex is not available, or the author is Codex or Gemini, a fresh subagent or a fresh pass audits it, as before.

## Plan and usage limits

| You use | Plan |
|---|---|
| Claude Code | a Claude plan with high usage; **Max** recommended |
| Codex | a ChatGPT plan that includes Codex |
| Gemini (relay only, optional) | Google AI Pro or Ultra; the Antigravity quota on Pro is small |

Usage is metered in rolling windows (for example 5 hours). When a window runs out, workers fail with an error like `You've hit your 5-hour limit · resets 1:50pm`. Nothing is lost: files stay on disk and commits are kept. Interactive: resume after the reset ([autonomous-run.md](autonomous-run.md#usage-limits)). Relay: the next agent continues by itself. To make an allowance last longer, cap parallel workers at 2.

Current plans: <https://support.claude.com>, <https://chatgpt.com/pricing>, <https://one.google.com/about/ai-premium>.

## A shared Mathlib (optional, saves gigabytes)

Every Lean project normally downloads its own Mathlib (about 5 GB with the compiled cache). If you verify several papers, share one copy:

```bash
mkdir -p $ROOT/lean-common
```
Each project's `lakefile.toml` then sets `packagesDir = "../lean-common/packages"` (the template has the line). **All projects sharing it must pin the same Mathlib version.** Never run `lake update` in one project without updating the others.

## Permissions

**Interactive Claude Code** asks before running commands. To let it work while you are away, allow the few commands the workflow needs, **for this project only**: type `/permissions` and add these **allow** rules under **Project settings (local)**:
```
Bash(lake:*)
Bash(git:*)
Bash(python:*)
```
(add `Bash(python3:*)` on macOS/Linux). Keep everything else on "ask". Do not grant blanket permissions, and do not let the agent edit its own permission settings.

**In the relay** nobody can answer a question, so each agent has a fixed allow list instead:

| Agent | Allow list |
|---|---|
| Claude Code | `CLAUDE_CMD` in `scripts/relay.sh`: file tools, `lake`, `git`, `python`, read-only shell commands, `bash scripts/audit.sh`, and web reads of loogle.lean-lang.org and leansearch.net (Mathlib search) |
| Codex | `.codex/config.toml` (never ask, write only inside the project) and `.codex/rules/<project>.rules` (git without push, lake, the anchor checker) |
| Gemini | `agy --mode=auto -p <prompt>`; extra commands in `~/.gemini/antigravity-cli/settings.json` (see GUIDE-2, *Optional: add Gemini*) |

A refused command is not asked again: the agent records it in `source/status.md` and continues with what is allowed.
