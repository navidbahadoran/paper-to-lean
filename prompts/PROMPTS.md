# Prompt library

Paste these into Claude Code. Replace `<...>`. Each prompt assumes `CLAUDE.md` is in place, because the standing rules carry most of the instructions.

---

## 1. Kick-off (first session)

This runs everything at once: statements, graph, first theorem. To do it in three supervised stages (recommended the first time), use the prompts in [GUIDE-1-INTERACTIVE.md](../docs/GUIDE-1-INTERACTIVE.md), Steps 19, 20 and 21, instead.

```
Read CLAUDE.md and follow it. Paper: source/<paperx>_work.tex (a copy of source/<paperx>_frozen.tex). Main theorems in order: <THEOREM LIST>.

Phase 1, architecture: use lean-project-architecture to plan the modules of <PaperX>Prob, <PaperX>Model, <PaperX> and <PaperX>Anchor. Write the model, the definitions and the assumptions in <PaperX>Model.

Phase 2, statements: write one anchor per main theorem in <PaperX>Anchor (exact statement, `sorry` proof). Audit each with a fresh lean-statement-audit subagent, record it in anchors.toml with its hash, and run scripts/check_anchors.py.

Phase 3, graph: use build-proof-dependency-graph with these anchors as roots (see docs/06 of paper-to-lean): source/DEPGRAPH.md and source/DEPGRAPH_COVERAGE.md, parallel extraction, independent reviews, all linter gates passed, export source/depgraph.json. If the skill's linter needs a JSON frozen-anchor manifest, generate it from anchors.toml.

Phase 4, proofs: work bottom-up through the closure of <first theorem> with parallel workers, per CLAUDE.md, until the milestone. Do not stop before the milestone except as CLAUDE.md allows.
```

## 2. Ask for a status summary (mid-run)

```
Summarize source/status.md in at most 8 lines: current theorem, inputs closed/open, running workers, latest patches. Then continue.
```

## 3. Resume after a pause or a closed session

Start with `claude --continue` (Windows Git Bash: `winpty claude --continue`), then:

```
Resume per CLAUDE.md. Read source/status.md and git log -15, check git status, keep what builds, commit, and continue the current campaign to its milestone.
```

## 4. Resume after a usage-limit failure

```
The usage limit has reset. Workers died on the rate limit: <list them, or say "see the errors above">. Per CLAUDE.md: check git status and each worker's partial files, keep what builds, discard broken partial files, commit, then relaunch the dead workers from where they stopped. Run at most 2 workers in parallel. Continue to the milestone.
```

## 5. Next milestone (after you have reviewed one)

```
Milestone <thm> reviewed. Decisions: <accept all patches | reject P-0xx because … | none>. Continue per CLAUDE.md with <next theorem> under the current assumptions in source/<paperx>_work.tex.
```

## 6. Correction (the agent holds or assumes something wrong)

```
Correction: <fact, e.g. "patch set 2 is already in source/<paperx>_work.tex (lemma uniform_bound is present)">. Drop the hold on <items> and continue per CLAUDE.md.
```

## 7. Rebase onto a revised paper (only at a milestone)

```
Source rebase per CLAUDE.md:
1. source/<paperx>_frozen_v2.tex is the new frozen source (the author's revised paper). Keep source/<paperx>_frozen.tex as history.
2. Diff source/<paperx>_work.tex against source/<paperx>_frozen_v2.tex. Carry over any of your patches that the revision lacks, and log the rebase in source/patch_log.md. Then set source/<paperx>_work.tex to the result.
3. For each anchor whose source changed in meaning, create a versioned successor, audit it, and mark the old one SUPERSEDED. If the new hypotheses imply the old ones, prove a bridge lemma and restate the proved theorems as one-line corollaries instead of re-proving them.
4. Remap line references; run check_anchors.py; commit.
5. Continue with <next theorem>. Write source/milestone_rebase.md when the rebase is done.
```

## 8. Add-on corollary to a sealed theorem

```
Add-on to Theorem <n> (not a new milestone): prove in Lean that <claim>. Route: <sketch, or "choose a route and log it in decisions.md">. State it as a separate corollary <name>; do not change the sealed <thm>. Freeze it with a statement audit and seal it with kernel replay and a seal audit. Log any paper patch. If the route fails, record why in decisions.md and stop the add-on. Then continue with <current campaign>.
```

## 9. Verify a claim outside the main theorems

```
Add an anchor for <label> (<one-line description>) in <PaperX>Anchor, audit it, and prove it after the current milestone, as its own milestone milestone_<label>.md.
```

## 10. Prepare for publication

```
Use lean-public-release. Produce a public-ready copy of this project in ../<paperxlean>-public: no .claude/, no CLAUDE.md, no working files in source/ except patch_log.md; lint warnings fixed; README with a theorem ↔ Lean table (name, file, state), the build command and the #print axioms output for each main theorem; a LICENSE placeholder. Do not push anything.
```

## 11. Handover between agents (Claude Code ⇄ Codex)

Use when one agent has hit its usage limit and you start the other in the same folder (only one agent at a time). Replace <AGENT> with `claude` or `codex`.

```
Handover per CLAUDE.md (Codex: per AGENTS.md). Read source/status.md, git log --oneline -15 and git status. Uncommitted files are interrupted work from the previous agent: keep what builds, discard broken partial files, commit. Then continue the current campaign toward its milestone with at most 2 parallel workers. Tag commits with "(agent: <AGENT>)". Before you stop for any reason, commit everything that builds and update source/status.md.
```
