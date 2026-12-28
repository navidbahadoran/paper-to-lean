# Start here: verifying your paper X, from zero

This page is a one-page overview of the whole process. **To actually do it, follow one of the two guides**, which give every command in order: [GUIDE-1-INTERACTIVE.md](GUIDE-1-INTERACTIVE.md) (one agent, you watch) or [GUIDE-2-RELAY.md](GUIDE-2-RELAY.md) (Claude Code and Codex, optionally Gemini, unattended). [STEP-BY-STEP.md](STEP-BY-STEP.md) helps you choose. The numbered documents give the background.

## Do I need to clone this repository?

**Yes, once.** This repository is a toolkit: documentation, templates (`CLAUDE.md`, `lakefile.toml`, `anchors.toml`, report formats), helper scripts and prompts. You do **not** work inside it. You copy files from it into a **new, separate Lean project for your paper**.

```bash
cd $ROOT                         # your projects folder, e.g. D:/Programming or ~/programming
git clone https://github.com/navidbahadoran/paper-to-lean.git
git clone https://github.com/scottnarmstrong/LeanAutoformalizationSkills.git
```

You end up with three folders side by side:

```
$ROOT/
├── paper-to-lean/                 this toolkit (read it, copy from it; never edit for a paper)
├── LeanAutoformalizationSkills/   the agent skills (linked into each project)
├── lean-common/                   optional shared Mathlib
└── paperxlean/                    YOUR project for paper X (created in step 2)
```

For a second paper Y you create `paperylean/` the same way; the toolkit and skills are reused.

## The whole process in 9 steps

| # | You do | The agent does | Time |
|---|---|---|---|
| 1 | install Git, Python, Lean (elan), Claude Code; clone the two repositories; choose a model and plan ([01](01-setup.md)) | — | 1–2 h, once per computer |
| 2 | create the Lean project, pin Mathlib, copy templates and scripts, install the skills ([02](02-create-project.md)) | — | 30 min |
| 3 | put your paper in as one `.tex` file, in two copies: frozen and working ([03](03-prepare-source.md)) | — | 15 min |
| 4 | fill in `CLAUDE.md`: the paper's name, its main theorems in order, its assumptions ([04](04-standing-rules.md)) | — | 30 min |
| 5 | start Claude Code, `/model opus` (Opus 5.6 from Claude Code 2.1.354), paste the kick-off prompt (relay: `bash scripts/campaign.sh statements && bash scripts/relay.sh`) | writes the model and assumptions in Lean; writes each main theorem's Lean statement; a separate auditor checks each one against your LaTeX; freezes and hashes them ([05](05-freeze-statements.md)) | 1–3 h |
| 6 | (read the graph summary, 15 min) | builds the dependency graph of the whole paper beneath those statements, with independent review ([06](06-dependency-graph.md)) | 1–3 h |
| 7 | check in occasionally; resume after usage limits | proves bottom-up: general tools → model → lemmas → theorem; patches its working copy of the paper when a proof step is wrong; commits after each green build ([07](07-autonomous-run.md)) | hours per theorem |
| 8 | at each milestone: read the report, decide on patches ([08](08-milestones-and-sealing.md)) | seals the theorem: no `sorry`, axiom check, kernel replay, independent seal audit; writes the report and stops | 15–60 min of your time |
| 9 | carry patches into your manuscript; send the agent to the next theorem ([09](09-patches-back-to-paper.md)) | — | 15 min per batch |

After the last theorem: upgrades, publishing and a DOI ([10](10-after-verification.md)).

## What "the agent" is, concretely

You open a terminal in `paperxlean/` and run `claude`. That is **Claude Code**, an AI assistant that can read and edit the files in that folder and run commands (`lake build`, `git commit`, `python …`). It reads `CLAUDE.md` first: your standing rules.

When it has a lot to do, it starts **subagents** (workers) that each take one lemma or module, and **auditors** that check statements independently. You see lines like `Agent "T3 Step 2: linearized reduction"` and `Waiting for 2 background agents`. You do not manage them; the main session (the orchestrator) does.

## What you will be asked to decide

The run is designed so that you are asked almost nothing between milestones. At milestones you decide:

1. **Do the Lean statements say what you mean?** Read the statement table (5 minutes).
2. **Which patches go into your real paper?** THEOREM and MAJOR patches need thought; MINOR ones are usually missing steps or citations.
3. **Anything stronger?** If Lean proved more than the paper states ("for every minimizer"), whether to upgrade the paper.
4. **Next theorem**, or stop.

## A realistic timeline

| When | What happens |
|---|---|
| day 1–2 | setup; statements frozen and audited; dependency graph built. Early audits often find false clauses in some lemmas, which you fix in the paper before proving starts |
| then, per theorem | a few hours to half a day of agent time, plus waits for usage-limit resets; a milestone report with its patches |
| at each milestone | 15–60 minutes of your time: read the statements and patches, carry the patches into your paper |
| later | add-ons (stronger statements, uniqueness, remarks you want verified) and a rebase if you revise the paper |

## If something looks wrong

See [11-troubleshooting.md](11-troubleshooting.md). The three most common issues:
- **The agent stopped without a milestone:** type `continue per CLAUDE.md`.
- **"hit your 5-hour limit":** wait for the reset time it shows, then paste [PROMPTS.md, prompt 4](../prompts/PROMPTS.md).
- **The agent is waiting for something you already did** (a patch already applied, say): tell it so explicitly ([PROMPTS.md, prompt 6](../prompts/PROMPTS.md)).
