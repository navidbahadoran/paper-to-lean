# 3. Prepare the paper's source

## 3.1 One file

The agent works best with **one `.tex` file** that contains the whole paper, appendices included.

- If your paper uses `\input{}` / `\include{}`, flatten it, for example with `latexpand main.tex > paperx.tex` (part of TeX Live), or ask Claude Code to do it.
- Keep the bibliography as is; it is not needed.
- Make sure **every theorem, lemma, proposition, corollary, assumption and definition has a `\label{}`**, and so do the key displayed equations. The whole workflow refers to results by label. Unlabelled results get anonymous names and are hard to track.
- Use stable, meaningful labels (`lem:t1_row_scores`, not `lem:5`). Do not rename them later: Lean files cite them.

## 3.2 Two copies

```bash
cp /path/to/paperx.tex source/paperx_frozen.tex
cp source/paperx_frozen.tex source/paperx_work.tex
git add source && git commit -m "Paper X source: frozen and working copies"
```

| File | Who edits | Purpose |
|---|---|---|
| `paperx_frozen.tex` | nobody | the paper exactly as you gave it; the baseline for every diff |
| `paperx_work.tex` | the agent only | patched whenever a proof needs it; every patch is logged |
| your real manuscript (Overleaf, etc.) | you | patches are carried over in batches at milestones ([09](09-patches-back-to-paper.md)) |

**Why the agent gets its own copy.** If the agent had to ask you every time a proof step is wrong, it would stop dozens of times. With its own copy, it fixes the problem, logs it with a severity, and keeps going. You review the log at the milestone and decide what goes into the real paper. Nothing reaches your manuscript without you.

## 3.3 Line references and labels

Lean files and reports cite the paper like this:

```
l.2806 [app:proof_hybrid_variance]
```

That is, a line number in `paperx_work.tex` plus the `\label` of the unit that contains it. `scripts/texlabels.py` computes that label:

```bash
python scripts/texlabels.py source/paperx_work.tex 2806
```

`scripts/check_anchors.py` verifies, across every Lean file, that each `l.N [label]` still points into the right labelled unit. So when a patch shifts lines, stale references are caught: the agent remaps them rather than leaving wrong pointers.

## 3.4 If you revise the paper during the run

Do **not** edit `paperx_frozen.tex` or `paperx_work.tex` while the agent is running. Instead, at the next milestone:

1. Save your revised paper as `source/paperx_frozen_v2.tex`.
2. Give the agent the **rebase prompt** ([`prompts/PROMPTS.md`](../prompts/PROMPTS.md) §7). It diffs, carries its own patches over, updates the affected anchors, and re-audits them.

If your revision only replaces hypotheses with new ones that imply the old ones (for example merging two assumptions into one from which the old ones follow), the already-proved theorems carry over through a short bridge lemma. They do not need to be redone.
