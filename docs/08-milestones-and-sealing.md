# 8. Milestones and sealing

## 8.1 How a theorem gets finished

```
frozen anchor (sorry)
   │
   ├─ reduce:    thm_foo_of_inputs : inputs 1..k  ⟹  exact conclusion
   ├─ discharge: each input proved from the theorem's own hypotheses
   ├─ provider:  thm_foo_final with exactly the anchor's binders
   ├─ seal:      anchor proof := thm_foo_final …   (diff: proof body, state line, one import)
   ├─ check:     #print axioms → [propext, Classical.choice, Quot.sound]
   ├─ replay:    every constant in the closure re-checked by the kernel in an empty environment
   └─ audit:     fresh auditor: SEAL AUDIT: PASS
```

The **reduce-then-discharge** pattern is what makes large theorems tractable. The orchestrator first proves "the theorem follows from these six facts", which is mostly algebra and limit bookkeeping. Then it hands each fact to workers. Progress is then measurable: "five of six inputs closed".

## 8.2 The milestone report

`source/milestone_<thm>.md` (template: [`templates/source/milestone_TEMPLATE.md`](../templates/source/milestone_TEMPLATE.md)) contains:

1. **Statement**: the paper's statement (quoted) and the Lean statement, with a table mapping each paper hypothesis to its Lean binder.
2. **Patches** since the last milestone, THEOREM and MAJOR first.
3. **General layer**: what was built (often reusable beyond the paper).
4. **Checks**: build, anchor check, axioms, kernel replay (number of constants), seal audit with the binder counts.
5. **Unused hypotheses and extra strength**: for example "Assumption 1 is not used", or "holds for every minimizer, not just one".
6. **Open items**: what is not formalized, and why it is not needed for this theorem.

## 8.3 Your 15–60 minutes at each milestone

1. **Read the statement table.** Does each Lean hypothesis correspond to something in the paper? Is the conclusion the paper's?
2. **Read THEOREM and MAJOR patches in full.** Decide whether you accept them for the real paper.
3. **Skim the MINOR patches.** These are usually missing citations, constants or one-line steps.
4. **Note unused hypotheses and extra strength.** These are candidate improvements to the paper ([10](10-after-verification.md)).
5. **Verify independently, if you like:**
   ```bash
   git log --oneline -3
   lake build PaperXAnchor
   python -I scripts/check_anchors.py
   echo 'import PaperXAnchor
   #print axioms PaperX.thm_foo' > /tmp/Ax.lean && lake env lean /tmp/Ax.lean
   ```
6. **Carry the patches to your manuscript** ([09](09-patches-back-to-paper.md)).
7. **Send the agent on** with PROMPTS.md, prompt 5 ("Next milestone"), plus any decisions.

## 8.4 Reading "unused hypothesis" correctly

If the report says a hypothesis is unused, it means **this Lean proof** did not need it. It does **not** automatically mean the paper can drop it:
- it may be needed to *derive* another hypothesis that the statement assumes directly. For example, a stability assumption is needed only to derive moment bounds for lagged variables, and the statement already assumes those moment bounds for the full regressor vector;
- it may be used by a later theorem.

Treat it as a prompt to restructure the assumptions, and check the other theorems first.

Likewise, if a theorem's statement assumes a stronger condition and the proof *derives* a weaker one from it, that does not mean the weaker one suffices. The implication goes one way only.
