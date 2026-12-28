# Concepts: the process, roles and what to expect

## The idea

A mathematical paper is a dependency graph: each main theorem rests on lemmas, each lemma on other lemmas, definitions, assumptions and outside results (textbook inequalities, Mathlib facts). Verifying the paper means:

1. **Stating** each main theorem in Lean, exactly as the paper means it.
2. **Checking your proof** in Lean: translating the paper's own argument, step by step, along its dependency graph from the bottom (general tools) to the top (the theorem). The agents follow your proof; they do not look for a different one. Where your argument has a gap, they fill the missing step and log it as a patch.
3. **Checking** that nothing was cheated: no `sorry`, no extra axioms, and statements still matching the paper.

Step 2 is the bulk of the work: tens of thousands of lines of Lean. An AI agent can do most of it when it has good skills, strict standing rules and a clear stopping criterion. Steps 1 and 3 need independent checks, which are also run by agents, but separate ones that have not seen the proof work.

## Roles

| Role | Who | Does |
|---|---|---|
| **Author** | you | sets up the project, picks the model, reviews milestone reports, decides which patches go into the real manuscript, handles co-authors |
| **Orchestrator** | Claude Code main session | reads the graph, plans, spawns workers, integrates their files, builds, commits, patches the working copy of the paper, writes status and milestones |
| **Workers** | subagents spawned by the orchestrator | each proves one node or module on its own files, then reports back |
| **Auditors** | fresh subagents with `lean-statement-audit` | compare a Lean statement with the LaTeX **without** seeing the proof work; return PASS / FAIL with reasons |
| **Lean kernel** | the Lean 4 checker | the final judge: a proof that builds with only the standard axioms is correct relative to its statement |

## Key terms

- **Frozen source** (`source/paperx_frozen.tex`): a byte copy of the paper at the start. Never edited. Used to compare.
- **Working copy** (`source/paperx_work.tex`): the agent's own copy. It patches this file freely and logs every patch.
- **Patch log** (`source/patch_log.md`): an id, location, FIND/REPLACE, reason and severity for every patch.
  - **MINOR**: wording, constants, rates, or one proof step.
  - **MAJOR**: a lemma statement changes, or an assumption is used that the proof did not cite.
  - **THEOREM**: a main theorem's hypotheses or conclusion change.
- **Dependency graph** (`source/DEPGRAPH.md`, built beneath the frozen anchors): nodes (theorem, lemma, definition, assumption, proof step, external result) and edges. The **cone** of a theorem is everything it depends on.
- **Anchor**: the frozen Lean statement of a main theorem (or of a key lemma), in its own file in a quarantined library (`PaperXAnchor`), proved first with `sorry`. Each anchor is listed in `anchors.toml` with the SHA-256 hash of its file, so it cannot change silently.
- **Provider**: the theorem in the proof libraries that has exactly the anchor's hypotheses and conclusion. Sealing replaces the anchor's `sorry` with a one-line call to the provider.
- **Seal**: the anchor's `sorry` is replaced by the provider; the axiom check, the kernel replay and an independent seal audit all pass.
- **Milestone**: a main theorem sealed, plus a report `source/milestone_<thm>.md`. The agent **stops** here and hands over to you.

## Library layers (inside the Lean project)

| Library | Content | Depends on |
|---|---|---|
| `PaperXProb` (or `PaperXTools`) | general mathematics the paper uses but Mathlib lacks: for example mixing inequalities, concentration bounds, matrix perturbation, coupling. Independent of the paper. | Mathlib |
| `PaperXModel` | the paper's model, definitions, assumptions as Lean structures, estimators | `PaperXProb` |
| `PaperX` | the paper's lemmas and theorems (the proofs) | both above |
| `PaperXAnchor` | frozen statements only. Quarantined: nothing in `PaperX` may import it | all three |

Rename `Prob` to whatever fits your field (`Analysis`, `PDE`, `Graph`, …). The point is that the general layer is reusable and could later be upstreamed to Mathlib.

## What to expect

| Item | Order of magnitude |
|---|---|
| Paper | a research paper with a handful of main theorems and a few dozen lemmas gives a dependency graph of a few hundred nodes |
| Lean produced | tens of thousands of lines; most of it is proofs, a minority is the reusable general layer, the frozen statements are a few hundred lines |
| Time per main theorem | about 3–12 hours of agent time, plus waits for usage-limit resets |
| Patches found | expect some in any long paper, mostly MINOR (a missing step or citation), occasionally MAJOR or THEOREM (a gap that changes a condition). Typical kinds: a constant defined circularly through the assumption that uses it, a step from sample to population quantities that is asserted but not shown, an argument that works on average but is used pointwise, a union bound over a set that grows with the sample |
| Human time | setup (half a day), plus 15–60 minutes per milestone |

The agent will often prove **more** than the paper states (for example "for every minimizer" where the paper says "the estimator"). Those become candidate upgrades to the paper: see [after-verification.md](after-verification.md).

## The whole process

| # | You do | The agents do | Time |
|---|---|---|---|
| 1 | install the tools and agents, clone this toolkit and the skills (guide Part A) | — | 1–2 h, once per computer |
| 2 | create the Lean project, copy the templates, put your paper in, fill in `CLAUDE.md` (guide Part B) | — | 45 min |
| 3 | start the agent with the statements prompt or campaign | write the model and assumptions in Lean and each main theorem's statement; a separate auditor checks each against your LaTeX; freeze and hash them ([statements.md](statements.md)) | 1–3 h |
| 4 | read and approve the statements (15 min) | — | — |
| 5 | start the dependency-graph stage | build the graph of everything beneath those statements, with independent review ([dependency-graph.md](dependency-graph.md)) | 1–3 h |
| 6 | check in occasionally | prove bottom-up: general tools → model → lemmas → theorem; patch the working copy of the paper when a step is wrong; commit after each green build ([autonomous-run.md](autonomous-run.md)) | hours per theorem |
| 7 | at each milestone: read the report, decide on patches ([milestones.md](milestones.md)) | seal the theorem: no `sorry`, axiom check, kernel replay, independent seal audit; write the report and stop | 15–60 min of your time |
| 8 | carry patches into your manuscript ([patches-to-paper.md](patches-to-paper.md)); start the next theorem | — | 15 min per batch |

## What you will be asked to decide

Almost nothing between milestones. At milestones:

1. **Do the Lean statements say what you mean?** Read the statement table (5 minutes).
2. **Which patches go into your real paper?** THEOREM and MAJOR patches need thought; MINOR ones are usually missing steps or citations.
3. **Anything stronger?** If Lean proved more than the paper states, whether to upgrade the paper ([after-verification.md](after-verification.md)).
4. **Next theorem**, or stop.

## What this does not do

- It does not check claims that are not in a main theorem's cone: remarks, informal "the same argument shows" sentences, simulation sections, appendices that no theorem uses. If you want those checked, add them as extra anchors.
- It does not check that the Lean statement is the *right* formalization beyond the auditors' judgement. Read the anchor files yourself: they are short.
- It is not free. Long runs use a lot of model usage; see [models-and-plans.md](models-and-plans.md#plan-and-usage-limits).
