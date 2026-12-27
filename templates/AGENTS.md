# Standing rules for Codex

This project is worked on by up to three agents in turn: Claude Code, OpenAI Codex and Gemini (Antigravity CLI). **Never at the same time.** Codex and Gemini both follow this file; replace `codex` below with `gemini` when you are Gemini.

1. **Follow `CLAUDE.md` in this folder as your standing rules.** It holds the goal, the working copy of the paper and the patch log, the faithfulness audits, the layers, the workflow, sealing, milestones and the stopping rules. Everything there applies to you, with two readings:
   - Where it names Claude models ("Orchestrator: Opus", "Sonnet workers"), read "the strongest available model of the agent that is running" for the orchestrator and auditors, and a cheaper model for routine Lean work if one is available.
   - Where it mentions subagents, use whatever parallel or sequential worker mechanism you have. If you have none, do the worker tasks yourself, one at a time, on disjoint files.
2. **Skills** are installed in `.agents/skills/` (lean-workflow, lean-orchestrator, lean-statement-audit, build-proof-dependency-graph, lean-search-discovery, lean-proof-patterns, and others). Use them as `CLAUDE.md` describes.
3. **Start of every session (handover):**
   - read `source/status.md`, the last 15 commits (`git log --oneline -15`) and `git status`;
   - uncommitted files are interrupted work from the previous agent: keep what builds, discard broken partial files, commit;
   - then continue the current campaign from `source/status.md`.
4. **Tag your work:** end each commit message with `(agent: codex)` and mark your entries in `source/status.md` the same way.
5. **Before you stop** (milestone, usage limit, blocker): commit everything that builds and update `source/status.md`, so the other agent can continue.
6. Do not edit `CLAUDE.md`, `AGENTS.md`, `anchors.toml` audit records, or anything outside this folder.
7. **Run routine commands as single, plain commands** so the project's allow rules apply without prompts: `git add <file> <file> ...`, `git commit -m "..."`, `git status`, `git diff --cached --stat`, `lake build <target>`, `lake env lean <file>`, `python -I scripts/check_anchors.py`. Do not wrap them in PowerShell pipelines, variables, `;`-chains or `if` blocks; if you need a file list, write it out explicitly in the `git add` command.
