# CURRENT CAMPAIGN: rebase to the revised paper

source/<paperx>_frozen_v2.tex is the author's revised paper (read-only). What changed:
- <e.g. Assumptions 2 and 3 merged into Assumption 2 (\label{a:...})>
- <e.g. Theorem 1 now has three parts>
- <patches P-001..P-0xx are already in it>

Tasks, in order:
1. Run scripts/texlabels.py on the new file. In anchors.toml map every old label to its new label or statement. List removed or renamed labels in source/rebase_labels.md.
2. Prove, as a bridge lemma, that the new assumptions imply the hypotheses the sealed proofs used. Seal it.
3. Add versioned anchors (`thm_x_v2`) as corollaries of the sealed theorems plus the bridge, without re-proving them. Keep the old anchors, marked superseded.
4. If a new statement does not follow as written, do not weaken it: write a patch, numbered after the last one.
5. Write source/milestone_rebase.md.

Then stop.
