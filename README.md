# paper-to-lean

> **As of December 2026.** Tool versions, model names and plan limits change. Where a command fails, check the linked official page. The workflow does not depend on them.

**paper-to-lean** is a step-by-step workflow that **checks the proofs in your own mathematical paper, step by step, in Lean 4**. It does not find proofs for you: it takes the theorems and proofs you wrote, has AI coding agents (Claude Code, OpenAI Codex, optionally Gemini) translate them into Lean, and lets Lean confirm every step. Where a step is wrong, missing or uses an assumption you did not cite, you get the exact place and a fix for your paper. You step in only at milestones and do not need to know Lean.

It works for any paper whose main results are theorems with written proofs (probability, statistics, econometrics, analysis, optimization, …).

## Start here

1. **Pick a path** and open its guide. Each one goes from an empty computer to a verified theorem, one command at a time, with a check after every step.

   | | **Interactive** | **Unattended relay** |
   |---|---|---|
   | Guide | **[GUIDE-1-INTERACTIVE.md](docs/GUIDE-1-INTERACTIVE.md)** | **[GUIDE-2-RELAY.md](docs/GUIDE-2-RELAY.md)** |
   | Agents | one: Claude Code **or** Codex | Claude Code **and** Codex in turn (optionally Gemini) |
   | Plans | one | two (three with Gemini) |
   | You give it work by | pasting prompts ([PROMPTS.md](prompts/PROMPTS.md)) | `bash scripts/campaign.sh <stage>`, then `bash scripts/relay.sh` |
   | Usage limit hit | you wait for the reset | the next agent continues |
   | You are needed | while it runs | only at milestones |
   | Best for | your first paper | long proof runs while you are away |

   Not sure? Start interactive. The same project can switch to the relay later, and you can step in by hand during a relay (`bash scripts/go.sh claude`).
2. **Run the toy paper first** ([examples/toy-paper](examples/toy-paper/README.md)): a one-page paper with two theorems, about two hours of agent time. It checks your setup and shows every stage once.
3. **Then your paper.** Revised the paper after a full run and want a fresh verification? Clean the same project: [start over](docs/GUIDE-2-RELAY.md#start-over-on-a-final-version-of-the-paper).

## What it does

1. **Freezes the statements.** Each main theorem is written in Lean, checked against your LaTeX by an independent agent, and locked. You read and approve these few statements: this is where your judgment is essential.
2. **Maps the paper.** A dependency graph of every lemma, definition, assumption and outside result the theorems rest on.
3. **Checks your proofs step by step, bottom-up.** The agents follow your own arguments from the general tools up to each theorem. When a step of your proof is wrong or incomplete, the agent fixes its own copy of the paper and logs a patch (MINOR / MAJOR / THEOREM) instead of stopping to ask.
4. **Seals each theorem.** No `sorry`, only the three standard axioms (`propext`, `Classical.choice`, `Quot.sound`), a kernel replay and an independent audit; then a milestone report.
5. **Brings the fixes back.** Exact FIND/REPLACE patches for your real manuscript.

A reader of the result only needs to read the Lean *statements* (a few hundred lines); Lean checks the proofs.

## Models (December 2026)

| Agent | Model | How to set it |
|---|---|---|
| Claude Code | Opus 5.6 (`claude-opus-5-6`) | `/model opus` interactively; `CLAUDE_MODEL=` for the relay |
| Codex | GPT-6.2 Sol (`gpt-6.2-sol`), effort high | `.codex/config.toml`, or `CODEX_MODEL=` |
| Gemini (optional, Antigravity CLI `agy`) | Gemini 4 Carbon (`gemini-4-carbon-high`) | `GEMINI_MODEL=`; list yours with `agy models` |

Roles, plans and permissions: [models-and-plans.md](docs/reference/models-and-plans.md).

## Before you start

| You need | Notes |
|---|---|
| your paper as **one `.tex` file**, every result with a `\label` | appendices included; simulations and remarks are not verified |
| **~10 GB disk, 16 GB+ RAM**, a computer that can stay on for hours | Windows (Git Bash), macOS or Linux |
| a **paid plan** per agent: Claude (Max recommended), ChatGPT with Codex, optionally Google AI Pro/Ultra | nothing is lost at a usage limit |
| **half a day** of setup, then **3–12 h of agent time per theorem** | plus 15–60 min of your time per milestone |
| **no Lean experience** | but you read each main theorem's Lean statement ([FAQ](docs/reference/faq.md#reading-a-lean-statement)) |
| your **co-authors' agreement** | your paper's text goes to each agent's provider; keep the Lean repository private until publication |

## What is in this repository

| Path | Contents |
|---|---|
| [`docs/GUIDE-1-INTERACTIVE.md`](docs/GUIDE-1-INTERACTIVE.md), [`docs/GUIDE-2-RELAY.md`](docs/GUIDE-2-RELAY.md) | the two guides: the only step-by-step instructions |
| [`docs/reference/`](docs/reference/README.md) | background: concepts, models, statements, dependency graph, milestones, patches, troubleshooting, FAQ |
| [`examples/toy-paper/`](examples/toy-paper/README.md) | the practice paper and what to expect |
| [`prompts/PROMPTS.md`](prompts/PROMPTS.md) | prompts for interactive runs: kick-off, resume, usage limits, next milestone, rebase, handover |
| [`templates/`](templates/) | files copied into your project: `CLAUDE.md`, `AGENTS.md`, `.codex/` settings, `anchors.toml`, `lakefile.toml`, status, patch-log and milestone templates, campaigns |
| [`scripts/`](scripts/) | `relay.sh`, `go.sh`, `campaign.sh`, `setup_relay.sh`, `audit.sh`, `check_anchors.py`, `texlabels.py`, `patch_hunks.py` |

## Credits

This workflow is built on **[LeanAutoformalizationSkills](https://github.com/scottnarmstrong/LeanAutoformalizationSkills)** by Scott Armstrong, a collection of agent skills (`lean-workflow`, `lean-orchestrator`, `lean-statement-audit`, `build-proof-dependency-graph`, `lean-search-discovery`, `lean-proof-patterns`, and others). Its documentation is under CC BY 4.0 and its code under Apache-2.0; see that repository's `LICENSE`, `LICENSES/` and `THIRD_PARTY_NOTICES.md`. This repository does **not** redistribute those skills. You install them from the original repository (see [docs/01-setup.md](docs/reference/models-and-plans.md)).

What this repository adds on top of the skills:

- an **autonomous, milestone-only** operating mode: the agent fixes the paper on its own copy instead of asking the author, and stops only when a whole theorem is proved;
- **standing rules** (`CLAUDE.md`) that make long unattended runs reliable;
- a **frozen-anchor discipline**: hashed statements, a label-anchored line-reference checker, a seal procedure with kernel replay;
- a **patch-severity system** and a procedure to carry patches back to the real manuscript;
- prompts and procedures for **resuming, usage limits, rebasing** onto a revised paper, and **add-on corollaries**.

The underlying formal mathematics relies on **[Mathlib](https://github.com/leanprover-community/mathlib4)** and the **[Lean 4](https://lean-lang.org)** theorem prover.

## License and attribution

Copyright © 2026 Navid Bahadoran.

This repository (documentation, templates, prompts and Python scripts) is licensed under the
[Creative Commons Attribution 4.0 International License](https://creativecommons.org/licenses/by/4.0/)
(CC BY 4.0); the full legal code is in [LICENSE](LICENSE). You may share and adapt this material
for any purpose, including commercially, provided you give appropriate credit, link to the
license, and indicate if changes were made. A suitable attribution is:

> paper-to-lean by Navid Bahadoran, <https://github.com/navidbahadoran/paper-to-lean>, licensed under CC BY 4.0.

If you use this workflow for a paper, please cite it (see [CITATION.cff](CITATION.cff)) and also
credit [LeanAutoformalizationSkills](https://github.com/scottnarmstrong/LeanAutoformalizationSkills)
by Scott Armstrong (CC BY 4.0), on which it builds.
