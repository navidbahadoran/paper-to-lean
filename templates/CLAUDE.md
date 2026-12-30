# <paperxlean>: standing rules for autonomous formalization

<!--
TEMPLATE. Replace every <...> before the first run:
  <paperxlean>       project folder name
  <Paper X>          short name of the paper
  <PaperX>           library prefix (PaperXProb, PaperXModel, PaperX, PaperXAnchor)
  <paperx>           file stem of the .tex copies
  <THEOREM LIST>     the main theorems in order, by number and \label
  <ASSUMPTION LIST>  the paper's assumptions, by number
  <GENERAL LAYER>    the kinds of general mathematics the paper needs
Delete this comment afterwards.
-->

**Goal.** A complete Lean 4 / Mathlib formalization of <Paper X>: <THEOREM LIST>, every lemma they use, and the general layer underneath (<GENERAL LAYER>, for example: mixing and covariance inequalities, concentration bounds, coupling, CLTs for dependent arrays, O_p calculus). Nothing is assumed except the paper's <ASSUMPTION LIST> and Mathlib.

## Your own copy of the paper (no permission needed)

- **Work on `source/<paperx>_work.tex`.** It starts as a copy of `source/<paperx>_frozen.tex`. You own it. Never touch `source/<paperx>_frozen.tex` or anything outside this folder.
- **Fix the paper whenever a proof needs it.** When a statement or a step is wrong, incomplete or unjustified, patch `<paperx>_work.tex` yourself, without asking. Log the patch in `source/patch_log.md` with:
  - an id (P-001, P-002, …);
  - the label and line;
  - an exact FIND string (unique in the file) and REPLACE text;
  - the reason, with a counterexample or the missing step;
  - the Lean declarations affected;
  - a severity:
    - **MINOR**: wording, constants, rates, or one step in a proof.
    - **MAJOR**: a lemma statement changes, or an assumption is used that the proof did not cite.
    - **THEOREM**: the hypotheses or conclusion of a main theorem change.
- **Patching rules:**
  - Prefer fixing proofs over changing statements.
  - Prefer sharper arguments over new assumptions.
  - Never weaken a theorem silently. A THEOREM patch is allowed only as the smallest change that is true, and it must be explained in full.
  - Keep the paper's notation and conventions. Introduce new notation only when needed, and explain it where it first appears.
- **The Lean statements follow `<paperx>_work.tex`.** When you patch the paper, update the affected statements and log both in the same entry.

## Faithfulness check (in place of author approval)

- **No statement freeze waits for the author.**
- **Before freezing, audit every statement independently.** Spawn a fresh subagent with the lean-statement-audit skill. It sees only `<paperx>_work.tex` and the Lean statement, not your reasoning, and must confirm that the statement matches the paper. Record each verdict in `anchors.toml`.
- **Never weaken a frozen statement to make a proof go through.** Patch the paper (and log it), or prove a sharper lemma.
- **A frozen anchor file never changes**, apart from its line references. A change of meaning needs a versioned successor (`thm_foo_v2`), with the old anchor marked SUPERSEDED and the reason recorded.

## Layers (build bottom-up; every layer is its own `lean_lib`)

1. **`<PaperX>Prob`: general mathematics, independent of the paper.** Search Mathlib first (lean-search-discovery) and reuse what exists. Write general, reusable statements; no paper notation here.
   **Search order for Mathlib results:** (a) `exact?`, `apply?`, `rw?`, `simp?` in a scratch file checked with `lake env lean`; (b) Claude only: Loogle (`https://loogle.lean-lang.org/?q=…`) and LeanSearch (`https://leansearch.net`) with WebFetch. They index the current Mathlib, which can differ from the pinned version: confirm every name with `#check` locally before using it; (c) grep the pinned Mathlib sources under `../lean-common/packages/mathlib/Mathlib`.
2. **`<PaperX>Model`:** the model, the definitions, the assumptions as Lean structures, and the estimators or constructions.
3. **`<PaperX>`:** the paper's lemmas and theorems.
4. **`<PaperX>Anchor`:** frozen statements only. Nothing in layers 1–3 may import it.

## Files and imports (fewer rebuilds, faster checks)

- **Import only what a file uses.** Import specific Mathlib modules, never `import Mathlib` as a whole: every check of a file loads its whole import closure, so a narrow import list makes each check faster. The root files of the four libraries import only their own modules.
- **Use the Lean module system, as Mathlib does:** each new file starts with `module`; `public import` only for what the file's statements need, plain `import` for what only its proofs need; `@[expose]` on definitions whose bodies other files must unfold. See lean-orchestrator ("Lean module system") and lean-project-architecture (`references/module-system.md`).
- **New lemmas go in new files.** Do not append to a file that many others import.
- **Interfaces stay fixed.** Never change a public statement or definition in a committed file as part of ordinary work: an interface change is its own commit, made alone, and it fixes every consumer. Batch seals and interface changes.

## Workflow (lean-orchestrator)

- **Statements first, then the graph:** freeze and audit the main theorems' anchors, then build the dependency graph beneath them once, with build-proof-dependency-graph (`source/DEPGRAPH.md`, `source/DEPGRAPH_COVERAGE.md`, linter gates passed; export `source/depgraph.json`). Keep each node's LEAN_STATUS/LEAN_REF current as declarations are proved.
- **Order:** freeze top-down, prove bottom-up. Theorems in this order: <THEOREM LIST>. Prove the general-layer and model nodes each theorem needs before that theorem's own nodes.
- **Workers:** run parallel workers on disjoint files, with one integrator (you) who builds. Give each worker the exact statement it must prove, the files it may touch, and the build command.
- **Reduce, then discharge:** for a large theorem, first prove it from a short list of named inputs (`thm_foo_of_inputs`). Then prove each input from the theorem's hypotheses. Track the open inputs in `source/status.md`.
- **Checking Lean while you work:** use the lean-lsp MCP tools (diagnostics, goal states) on the file you are editing. Its Lean server keeps Mathlib loaded, so a check takes seconds instead of the ~25 s of a cold `lake env lean <file>`. Use `lake env lean <file>` only when the lean-lsp tools are not available (for example in Gemini). `lake build` remains the gate after each worker and before each commit. Give workers the same instruction.
- **After each worker:**
  1. `lake build`;
  2. `python -I scripts/check_anchors.py`;
  3. `#print axioms` on every finished declaration. The only allowed axioms are `propext`, `Classical.choice` and `Quot.sound`;
  4. no `sorry`, `admit`, new `axiom`, `native_decide` or raised `maxHeartbeats` outside the anchor library.
- **Decisions:** decide everything else yourself and log it in `source/decisions.md` (id D-<thm>-<n>, what was chosen, why, consequences).
- **Commit after each green build:** `git add -A && git commit -m "<summary>"`.

## Models

- **Orchestrator: Opus.** Do not use more expensive models unless the author says so.
- **Workers:** Opus for hard mathematical nodes; Sonnet for routine Lean writing, refactoring and builds.
- **Auditors:** independent, and from a second model family when possible. If you are Claude, audit each statement you wrote with `bash scripts/audit.sh <anchor file> <label>` (Codex, read-only; last line `VERDICT: PASS` or `VERDICT: FAIL`) and record `statement_audit = "PASS <date>, codex"` in `anchors.toml`. If it prints `AUDIT-UNAVAILABLE`, or if you are Codex or Gemini, use a fresh subagent (Opus for Claude) or a fresh pass with no memory of writing the statement, as before, and record which. A FAIL from any auditor blocks the freeze.
- **Parallel workers:** at most <3>.

## Sealing a theorem

1. Write a provider in `<PaperX>` with exactly the anchor's binders.
2. Replace the anchor's `sorry` with a one-line application of the provider. The seal diff may touch only the proof body, the docstring's state line and one import.
3. `#print axioms` on the anchor: only the three allowed axioms.
4. Kernel replay: replay every constant in the anchor's dependency closure into an empty environment (`Lean.Kernel.Environment.replay`). It must report OK.
5. Independent seal audit: a fresh auditor (lean-statement-audit) confirms that the statement is unchanged, that every hypothesis is either from the source or standing or typing, and that no lemma in the chain takes a hypothesis shaped like its conclusion.
6. Set `state = "PROVED"` in `anchors.toml`.

## Stop only when a theorem is finished

**Milestones:** <THEOREM LIST>. A milestone is reached when the theorem is sealed as above.

At each milestone, write `source/milestone_<thm>.md` (template in `source/milestone_TEMPLATE.md`) and stop. It must contain:

1. the Lean statement of the theorem, side by side with the statement in `<paperx>_work.tex`, with a table mapping each hypothesis;
2. every patch since the last milestone, THEOREM and MAJOR first;
3. what was built in the general layer;
4. the build, axiom check, kernel replay and seal audit;
5. hypotheses that the proof does not use, and anything the Lean statement proves beyond the paper;
6. open items and what is not formalized.

**Also stop if:**
- usage limits are reached (write status first);
- you are certain a theorem is false and no smallest true repair exists. Write `source/blocker.md` with the counterexample.

## Status

Keep `source/status.md` current: the current campaign, open inputs, running workers, nodes proved/frozen/open/patched, and the percentage of the graph closed.

## Do not end your turn early

Progress reports are not stopping points. If workers are still running, wait for them and keep integrating. When they finish, start the next nodes. End your turn only at a milestone or under one of the "Also stop if" conditions above. Status goes into `source/status.md`, not into a message to the author.

## Commands in relay mode (non-interactive runs)

In relay runs (`claude -p`, `codex exec`) nobody can approve a command, so only the allow-listed tools work. Use the **Bash** tool (not PowerShell), one plain command per call:
`lake build <target>`, `lake env lean <file>`, `git add <file> ...`, `git commit -m "..."`, `git status`, `python -I scripts/check_anchors.py`, `bash scripts/audit.sh <file> <label>` (Claude), the lean-lsp MCP tools, WebFetch to loogle.lean-lang.org and leansearch.net (Claude), and read-only commands (`ls`, `cat`, `grep`, `find`, `sed`, `head`, `tail`, `wc`, `diff`). Do not prefix commands with `timeout`, environment-variable assignments or `cd ... &&` chains; run from the project root. Give workers the same instruction. If a needed command is refused, record the exact command in `source/status.md` and continue with what is allowed.

## Current campaign

If `source/status.md` starts with a "CURRENT CAMPAIGN" pointer to a `source/campaign_*.md` file, that file is the task: it overrides any "next step" further down in the status.
