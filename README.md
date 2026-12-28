# paper-to-lean

> **As of December 2026.** Tool versions, install commands, model names and plan limits change. Where a command below fails, check the linked official page. The workflow itself does not depend on them.

**paper-to-lean** is a step-by-step workflow for **machine-checking the theorems of your own mathematical paper in Lean 4**, with AI coding agents (Claude Code and/or OpenAI Codex, optionally Gemini) doing the formalization and you stepping in only at milestones. You do not need to know Lean.

It works for any paper whose main results are theorems with proofs (probability, statistics, econometrics, analysis, optimization, …): you follow the same steps for **your paper X**.

**Start here — pick one:**

- 🧑‍💻 **Work with one agent** (Claude Code *or* Codex), giving it prompts and checking in → **[Interactive guide](docs/GUIDE-1-INTERACTIVE.md)**
- 🔁 **Let Claude Code and Codex (and optionally Gemini) run unattended**, taking turns when one hits its usage limit → **[Relay guide](docs/GUIDE-2-RELAY.md)**

Each guide goes from an empty computer to a verified theorem, one command at a time. Not sure? Start with the interactive guide; the same project can switch to the relay later. [Compare the two](#two-ways-to-run-it).

## Models (December 2026)

| Agent | Model | How to set it |
|---|---|---|
| Claude Code | Opus 5.6 (`claude-opus-5-6`) | `/model opus` interactively; `CLAUDE_MODEL=` for the relay |
| Codex | GPT-6.2 Sol (`gpt-6.2-sol`), effort high | `.codex/config.toml`, or `CODEX_MODEL=` |
| Gemini (optional, Antigravity CLI `agy`) | Gemini 4 Carbon (`gemini-4-carbon-high`) | `GEMINI_MODEL=`; list yours with `agy models` |

Details and the roles of orchestrator, workers and auditors: [docs/01-setup.md](docs/01-setup.md#the-roles-need-different-strength).

## What it does

1. **Freezes the statements.** Each main theorem of your paper is written as a Lean statement, checked against your LaTeX by an independent agent, and locked (hashed). You read and approve these few statements: this is the one place your judgment is essential.
2. **Maps the paper.** It builds a dependency graph of everything those theorems rest on: lemmas, definitions, assumptions, proof steps and cited outside results.
3. **Proves bottom-up, autonomously.** An orchestrating agent and parallel workers prove the graph from general tools up to each theorem. When a step of your proof is wrong or incomplete, the agent fixes it on its own copy of the paper and logs a patch (MINOR / MAJOR / THEOREM), instead of stopping to ask you.
4. **Seals each theorem.** No `sorry`, only the three standard axioms, a full kernel replay and an independent audit, then a milestone report.
5. **Brings the fixes back.** You get exact FIND/REPLACE patches to carry into your real manuscript (for example in Overleaf, with track changes).

> **What "verified" means here.** Each main theorem of paper X has a Lean statement that an independent auditor has checked against the LaTeX. Lean's kernel has checked a proof that uses only the three standard axioms (`propext`, `Classical.choice`, `Quot.sound`), with no `sorry`. A reader only needs to read the *statements* (a few hundred lines). Lean checks the tens of thousands of lines of proof.

## Two ways to run it

| | **Path 1 — Interactive** | **Path 2 — Unattended relay** |
|---|---|---|
| In one sentence | you run **one agent** (Claude Code **or** Codex), give it prompts and check in while it works | a script runs **Claude Code, Codex and optionally Gemini in turn** without you; when one hits its usage limit the next continues |
| You give it work by | pasting prompts ([PROMPTS.md](prompts/PROMPTS.md)) | `bash scripts/campaign.sh <stage>` then `bash scripts/relay.sh` |
| You are needed | while it runs (questions, usage limits) | only at milestones, to read the report |
| Plans | one | two or three |
| Best for | your first paper; following the work closely | long proof campaigns while you are away |
| **Full guide, from an empty computer to a verified theorem** | **[docs/GUIDE-1-INTERACTIVE.md](docs/GUIDE-1-INTERACTIVE.md)** | **[docs/GUIDE-2-RELAY.md](docs/GUIDE-2-RELAY.md)** |

Both guides have the same four parts: **A** set up your computer (once) · **B** create the project for paper X · **C** run the agent(s): freeze the statements, build the dependency graph, prove each theorem · **D** bring the fixes into your paper. You can start with Path 1 and switch the same project to Path 2 later. Help choosing: [docs/STEP-BY-STEP.md](docs/STEP-BY-STEP.md).

## What you get at the end

- A Lean project `paperxlean/` that builds with `lake build` and proves every main theorem of paper X.
- A **patch log**: every place where the paper's proof was wrong, incomplete or under-cited, with an exact FIND/REPLACE fix and a severity (MINOR / MAJOR / THEOREM).
- A **milestone report** per theorem: the Lean statement side by side with the paper's, the patches, the axiom check, the kernel replay and the audit verdicts.
- Optionally, **stronger results** than the paper states, when the Lean proof establishes more (for example, uniformity over all minimizers).

## The workflow in one picture

```
paper X (LaTeX)
   │  freeze a copy, work on a second copy
   ▼
freeze statements ─► Lean statements of the main theorems ("anchors"), each with `sorry`,
   │                  audited against the paper by a fresh agent, hashed and locked
   ▼
dependency graph ──► beneath those anchors: every lemma, definition, assumption, proof step and
   │                  external result (nodes) and who uses whom (edges), independently reviewed
   ▼
autonomous loop ───► orchestrator agent + parallel worker agents walk each cone bottom-up:
   │                  general tools → model → lemmas → theorem; patch the paper when needed
   ▼
milestone ─────────► seal: no sorry, axiom check, kernel replay, independent seal audit, report
   │
   ▼  (human) carry patches back into the paper, decide on statement changes, next theorem
```

## Before you start

| You need | Notes |
|---|---|
| a paper whose main results are theorems with proofs, as **one `.tex` file** with `\label`s | appendices included; simulations and remarks are not verified |
| a computer with **~10 GB free disk, 16 GB+ RAM**, that can stay awake for hours | Windows (Git Bash), macOS or Linux |
| a **paid plan for your agent**: Claude (Max recommended) for Claude Code, or ChatGPT/OpenAI with Codex; **both** for the relay, plus optionally Google AI Pro/Ultra for Gemini (Antigravity CLI, `agy`) | long runs hit rolling usage limits; nothing is lost: you resume after the reset, or the relay switches agents |
| **half a day** for setup, then **3–12 h of agent time per theorem** | plus 15–60 min of your time at each milestone |
| **no Lean experience** | but you must read each main theorem's Lean *statement* (short); see [FAQ: reading a Lean statement](docs/12-faq.md#reading-a-lean-statement) |
| your **co-authors' agreement** | before changing the manuscript or publishing the Lean project; check your journal's AI-disclosure policy |

Your paper's text is processed by the agent's provider (Anthropic for Claude Code, OpenAI for Codex, Google for Gemini). Keep the Lean repository private until publication. More in the [FAQ](docs/12-faq.md).

## What is in this repository

| Folder | Contents |
|---|---|
| [`docs/`](docs/) | the two guides, a one-page overview ([START-HERE](docs/START-HERE.md)), and background documents 00–14 (below) |
| [`templates/`](templates/) | files you copy into your project: `CLAUDE.md` (the agents' standing rules), `AGENTS.md` (Codex and Gemini), `.codex` settings, `anchors.toml`, `lakefile.toml`, status/patch-log/milestone templates and ready-made campaigns |
| [`scripts/`](scripts/) | `check_anchors.py` (frozen-statement checker), `texlabels.py`, `patch_hunks.py` (patches → FIND/REPLACE for your manuscript), `relay.sh`, `go.sh`, `campaign.sh`, `setup_relay.sh` |
| [`prompts/PROMPTS.md`](prompts/PROMPTS.md) | ready-to-paste prompts for interactive runs: kick-off, resume, usage limits, next milestone, corrections, rebase onto a revised paper, handover |

## Background documents

| Step | Document | Time |
|---|---|---|
| 0 | [docs/00-overview.md](docs/00-overview.md): concepts, roles, what to expect | 10 min |
| 1 | [docs/01-setup.md](docs/01-setup.md): install Git, Python, Lean, Mathlib, Claude Code, the skills; **pick a model** | 1–2 h, once |
| 2 | [docs/02-create-project.md](docs/02-create-project.md): create the Lean project for paper X | 30 min |
| 3 | [docs/03-prepare-source.md](docs/03-prepare-source.md): frozen copy, working copy, labels | 15 min |
| 4 | [docs/04-standing-rules.md](docs/04-standing-rules.md): write `CLAUDE.md`, the agent's standing rules | 30 min |
| 5 | [docs/05-freeze-statements.md](docs/05-freeze-statements.md): Lean statements of the main theorems, audited and frozen | agent: 1–3 h, you: review |
| 6 | [docs/06-dependency-graph.md](docs/06-dependency-graph.md): the whole-paper dependency graph beneath those statements | agent: 1–3 h |
| 7 | [docs/07-autonomous-run.md](docs/07-autonomous-run.md): launch, monitor, resume, usage limits | agent: hours to days |
| 8 | [docs/08-milestones-and-sealing.md](docs/08-milestones-and-sealing.md): what a finished theorem looks like | — |
| 9 | [docs/09-patches-back-to-paper.md](docs/09-patches-back-to-paper.md): carry fixes into your real manuscript | 15 min per batch |
| 10 | [docs/10-after-verification.md](docs/10-after-verification.md): add-ons, statement upgrades, publishing, archiving | — |
| 11 | [docs/11-troubleshooting.md](docs/11-troubleshooting.md): what goes wrong and how to fix it | — |
| 12 | [docs/12-faq.md](docs/12-faq.md): costs, hardware, privacy, co-authors, reading a Lean statement | 10 min |
| 13 | [docs/13-codex-and-failover.md](docs/13-codex-and-failover.md): use OpenAI Codex too; switch agents when one hits its limit (manual or `scripts/relay.sh`) | 30 min setup |
| 14 | [docs/14-interactive-or-relay.md](docs/14-interactive-or-relay.md): run the agents interactively or as an unattended relay; give the relay a new campaign; read its log | 15 min |

## Quick start (if you already have Lean, an agent and the skills)

```bash
cd ~/programming                                  # wherever you keep projects
git clone https://github.com/navidbahadoran/paper-to-lean.git          # this toolkit (once)
git clone https://github.com/scottnarmstrong/LeanAutoformalizationSkills.git   # the skills (once)
lake new paperxlean math && cd paperxlean       # Lean project with Mathlib
# replace lakefile.toml with templates/lakefile.toml and pin Mathlib (docs/02), then:
lake update && lake exe cache get                 # download compiled Mathlib
mkdir -p source scripts
cp /path/to/paperx.tex source/paperx_frozen.tex
cp source/paperx_frozen.tex source/paperx_work.tex
cp ../paper-to-lean/scripts/*.py scripts/
cp -r ../paper-to-lean/templates/source/*.md source/
cp ../paper-to-lean/templates/anchors.toml .
cp ../paper-to-lean/templates/CLAUDE.md .
# edit CLAUDE.md: paper name, theorem list, library names (see docs/04)
python3 ../LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project .
git init && git add -A && git commit -m "Initial project for paper X"
claude                                            # then /model opus, then paste prompts/PROMPTS.md, prompt 1
```

Unattended instead (Claude Code and Codex installed and logged in; Gemini optional, via `agy login`):
```bash
bash ../paper-to-lean/scripts/setup_relay.sh      # adds relay.sh, go.sh, campaign.sh, AGENTS.md, .codex/ settings
bash scripts/campaign.sh statements && bash scripts/relay.sh
```

Options:
```bash
AGENTS="claude codex" bash scripts/relay.sh                    # which agents rotate (default: claude codex gemini, if installed)
CLAUDE_MODEL=opus CODEX_MODEL=<id> GEMINI_MODEL=<id> bash scripts/relay.sh   # model per agent (ids: codex --help, agy models)
bash scripts/go.sh claude                                       # interactive: one agent by hand, handover prompt typed (also: codex, gemini)
```

## Starting over on a final version of the paper

Keep the same project folder; clean it instead of creating a new one (full steps: [GUIDE-2-RELAY.md](docs/GUIDE-2-RELAY.md#start-over-on-a-final-version-of-the-paper)):
```bash
git tag pre-fresh-$(date +%F)                                   # old work stays in history
git rm -r -q PaperXProb PaperXModel PaperX PaperXAnchor         # your four libraries
for L in PaperXProb PaperXModel PaperX PaperXAnchor; do printf -- '-- root module\n' > $L.lean; done
cp /path/to/final.tex source/paperx_frozen.tex && cp source/paperx_frozen.tex source/paperx_work.tex
cp ../paper-to-lean/templates/anchors.toml .                 # then fill in its [meta] block
cp ../paper-to-lean/templates/source/{status,patch_log,decisions}.md source/
```
Remove old milestone and campaign files from `source/`, update the theorem list in `CLAUDE.md`, add a line there forbidding agents to read the tagged history, commit, then `bash scripts/campaign.sh statements`.

## Credits

This workflow is built on **[LeanAutoformalizationSkills](https://github.com/scottnarmstrong/LeanAutoformalizationSkills)** by Scott Armstrong, a collection of agent skills (`lean-workflow`, `lean-orchestrator`, `lean-statement-audit`, `build-proof-dependency-graph`, `lean-search-discovery`, `lean-proof-patterns`, and others). Its documentation is under CC BY 4.0 and its code under Apache-2.0; see that repository's `LICENSE`, `LICENSES/` and `THIRD_PARTY_NOTICES.md`. This repository does **not** redistribute those skills. You install them from the original repository (see [docs/01-setup.md](docs/01-setup.md)).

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
