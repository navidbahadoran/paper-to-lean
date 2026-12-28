# Standing rules: `CLAUDE.md`

Claude Code reads `CLAUDE.md` in the project root at the start of every session, including after a crash, a usage-limit reset or a `--continue`. Rules written there survive everything; instructions given only in chat do not. **This file is what makes a multi-day unattended run work.**

Start from [`templates/CLAUDE.md`](../../templates/CLAUDE.md) and replace every `<...>`. You can ask Claude to do it: it reads your `.tex` and fills in the theorem list, the assumptions and the general-layer topics. See [GUIDE-1-INTERACTIVE.md, Step 15](../GUIDE-1-INTERACTIVE.md#step-15-write-the-standing-rules-claudemd) for the prompt and a table of placeholders with examples. Check the theorem list and its order yourself.

## What each section does, and why it is there

| Section | What it does | What goes wrong without it |
|---|---|---|
| **Your own copy of the paper** | lets the agent patch `paperx_work.tex` without asking, with a logged severity | the agent stops at every flawed proof step to ask you; a 10-hour run becomes 40 interruptions |
| **Patching rules** | prefer fixing proofs, never weaken silently, smallest true repair | the agent "fixes" hard steps by adding assumptions or weakening conclusions |
| **Faithfulness check** | a fresh auditor checks each statement before it is frozen | the agent proves something easier than the paper's theorem, and the build is green anyway |
| **Never weaken a frozen statement** | statements are fixed once audited; changes need a versioned successor | the statement drifts while proofs are written |
| **Layers** | general → model → paper → anchors, with one-way imports | paper-specific hacks leak into general tools; anchors become importable and circular |
| **Workflow** | graph, order, workers on disjoint files, reduce-then-discharge, checks after each worker | workers overwrite each other; sorries creep in; failures are found late |
| **Models** | Opus orchestrator, Opus/Sonnet workers, a cap on parallel workers | the allowance runs out fast, or weak models stall on hard steps |
| **Sealing** | the exact procedure that turns "builds" into "verified" | "proved" means different things on different days |
| **Stop only at milestones** | clear stopping points with a report | the agent stops after every report and waits for "continue" |
| **Do not end your turn early** | keeps the orchestrator waiting for workers instead of ending | the session ends while workers run, and their results are never integrated |

## Choices you make in `CLAUDE.md`

1. **Theorem order.** Usually the paper's order. Put first the theorem whose cone is the foundation of the others (often consistency or recovery), so later theorems reuse its lemmas.
2. **Milestone granularity.** One milestone per main theorem is a good default. For a very long theorem, add an intermediate milestone (for example "all lemmas of Section 5").
3. **Parallel workers.** 3 is a good default; use 2 if you hit usage limits often.
4. **What counts as the paper's assumptions.** List them by number. The agent then flags any hypothesis it needs that is not in the list (a MAJOR patch).
5. **Severity thresholds.** Keep MINOR / MAJOR / THEOREM as defined. You will read THEOREM and MAJOR patches carefully, and MINOR ones in batches.

## Things you should *not* put in `CLAUDE.md`

- Permission to edit anything outside the project folder (Overleaf, your manuscript, other repositories).
- Permission to change its own permission settings or the anchor manifest's audit records.
- Instructions to skip the audits "to save time".
