# paper-to-lean

> **As of December 2026.** Tool versions, install commands, model names and plan limits change. Where a command below fails, check the linked official page. The workflow itself does not depend on them.

A practical, end-to-end workflow for **machine-checking every theorem of a mathematical paper in Lean 4**, run largely autonomously by an AI coding agent (Claude Code), with a human only at milestones.

It was developed while verifying the theorems of an econometrics paper (high-dimensional dynamic panels, about 6,500 lines of LaTeX, five main theorems and roughly 40 supporting lemmas) and is written so you can repeat it for **any paper X**.

> **What "verified" means here.** Each main theorem of paper X has a Lean statement that an independent auditor has checked against the LaTeX. Lean's kernel has checked a proof that uses only the three standard axioms (`propext`, `Classical.choice`, `Quot.sound`), with no `sorry`. A reader only needs to read the *statements* (a few hundred lines). Lean checks the tens of thousands of lines of proof.

---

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
| a **paid Claude plan with high usage** (Max recommended) | long runs hit rolling usage limits; nothing is lost, you resume after the reset |
| **half a day** for setup, then **3–12 h of agent time per theorem** | plus 15–60 min of your time at each milestone |
| **no Lean experience** | but you must read each main theorem's Lean *statement* (short); see [FAQ: reading a Lean statement](docs/12-faq.md#reading-a-lean-statement) |
| your **co-authors' agreement** | before changing the manuscript or publishing the Lean project; check your journal's AI-disclosure policy |

Your paper's text is processed by Claude (Anthropic's servers). Keep the Lean repository private until publication. More in the [FAQ](docs/12-faq.md).

## The steps at a glance

Full commands and checks for each step: **[docs/STEP-BY-STEP.md](docs/STEP-BY-STEP.md)**.

| Part | Steps |
|---|---|
| **A. Set up your computer (once)** | 1 create a ROOT folder · 2 Git · 3 Python 3.11+ · 4 Node.js · 5 Lean (elan) · 6 Claude Code · 7 plan and login · 8 clone this toolkit and the skills |
| **B. Create the project for paper X** | 9 `lake new` · 10 pin Mathlib · 11 download Mathlib · 12 create the four libraries · 13 copy templates and scripts · 14 install the skills · 15 put the paper in (frozen + working copy) · 16 write `CLAUDE.md` (Claude can fill it in) · 17 first commit |
| **C. Run the agent** | 18 start Claude Code, `/model opus` · 19 permissions · 20 freeze the theorem statements (you review them) · 21 build the dependency graph (skill + checker) · 22 start proving · 23 leave it running · 24 check progress · 25 what to type if it stops · 26 read the milestone report |
| **D. Bring fixes into your paper** | 27 get exact FIND/REPLACE pairs · 28 apply them · 29 repeat C–D for each theorem |
| **E. Optional: Codex + unattended relay** | 30 install Codex · 31 trust the project · 32 `bash ../paper-to-lean/scripts/setup_relay.sh` (one command) · 33 choose interactive or relay · 34 watch the log · 35 when it stops · 36 give it the next task |

## Read in this order

**New here? Follow [docs/STEP-BY-STEP.md](docs/STEP-BY-STEP.md):** 29 numbered steps from an empty computer to your first verified theorem (plus Part E, steps 30–36, to add Codex and run unattended), with the exact command and the expected result for each. [docs/START-HERE.md](docs/START-HERE.md) gives the same process as a one-page overview.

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

Templates you copy into your project are in [`templates/`](templates/), helper scripts in [`scripts/`](scripts/), and ready-to-paste prompts in [`prompts/PROMPTS.md`](prompts/PROMPTS.md).

## Run it unattended: Claude Code + Codex relay

Once your project works with Claude Code (Parts A–C), one command adds OpenAI Codex and the **relay**, which runs the two agents in turn, switches when one hits its usage limit, and stops when the theorem is finished:

```bash
cd ~/programming/paperxlean                       # your project
bash ../paper-to-lean/scripts/setup_relay.sh      # copies relay.sh, go.sh, AGENTS.md, .codex/ settings; checks both agents
bash scripts/relay.sh                             # unattended  (START_AGENT=codex ... to start with Codex)
bash scripts/go.sh claude                         # or interactive, with the handover prompt already given
```

Step-by-step with checks: [STEP-BY-STEP Part E](docs/STEP-BY-STEP.md#part-e--optional-add-codex-and-let-it-run-unattended-the-relay-about-30-minutes). Background: [docs/14-interactive-or-relay.md](docs/14-interactive-or-relay.md).

## Quick start (if you already have Lean, Claude Code and the skills)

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
claude                                            # then /model opus, then paste prompts/PROMPTS.md §1
```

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
