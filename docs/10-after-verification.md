# 10. After verification: upgrades, add-ons, publishing

## 10.1 Upgrading the paper's statements

Lean statements often come out **stronger** than the paper's wording, because Lean forces every quantifier to be explicit. Common cases:

| Lean proves | Paper says | Upgrade |
|---|---|---|
| bounds hold for **every** minimizer / initialization / factorization | "let θ̂ be the estimator … there exists Q" | "computed from **any** minimizer …, and let … be **any** normalized factorization" |
| a hypothesis is never used | lists it | restructure the assumptions (check all theorems first, see [08 §8.4](08-milestones-and-sealing.md#84-reading-unused-hypothesis-correctly)) |
| a constant is explicit | "for some constants" | name the constants |
| holds for any conditioning σ-field with property P | one specific σ-field | usually not worth stating; keep the paper's |

Keep upgrades **short**: put the generality in the setup sentence ("any …") rather than adding paragraphs. Remove claims that the formalization did **not** establish (for example "the criterion has a unique local minimizer", if only convergence was proved).

## 10.2 Add-on corollaries

To prove something extra about a sealed theorem without touching it:

```
Add-on to Theorem <n> (not a new milestone): prove in Lean that <claim>. Route: <sketch>. State it as a separate corollary <name>; do not change the sealed <thm>. Freeze it with a statement audit, seal it with kernel replay and a seal audit. Log any paper patch. If the route fails, record why in decisions.md and stop the add-on. Then continue with <current campaign>.
```

Example from a real run: "all limits of the alternating algorithm, from every initialization, have the same product". It was proved in about 40 minutes from the strong-convexity step already formalized, and the paper's remark was updated to claim uniqueness.

## 10.3 Claims outside the theorems

Results that no main theorem uses are never verified: general rate-condition appendices ("the following more general conditions also suffice"), finite-sample sections, remarks. For each one, decide:
- **verify**: add an anchor and a small campaign;
- **label it**: "not machine-checked" in the paper or the README;
- **move it** to a supplement.

## 10.4 Publishing

1. **Clean the repository:**
   - remove `.claude/`, `CLAUDE.md`, and working files in `source/` (status, decisions, graph JSON), or keep them in a separate `process/` folder if you want to document the process;
   - keep `source/patch_log.md` if you want to document the proof corrections;
   - fix lint warnings (`lean-public-release` skill);
   - make shared dependencies public, or vendor them; pin the toolchain and the Mathlib tag.
2. **README:** a table mapping each paper theorem to its Lean name, state and file; the build command; the `#print axioms` output; one sentence on what a reader must read (the anchor and model files only).
3. **Licence:** add `LICENSE` (Apache-2.0 is a common choice for Lean projects).
4. **Credits:** cite LeanAutoformalizationSkills, Mathlib and Lean; disclose AI assistance as your target journal requires.
5. **Co-authors:** agree on all of the above.

## 10.5 Archiving with a DOI

A GitHub link can change; a DOI does not.

1. Log in to <https://zenodo.org> with GitHub.
2. In Zenodo's GitHub settings, switch on archiving for the repository.
3. On GitHub, create a release (for example `v1.0-submission`). Zenodo archives it and issues a DOI.
4. Each later release gets its own DOI, plus a "concept DOI" that always points to the latest version.

In the paper:
> All theorems in this paper have been formally verified in the Lean 4 proof assistant; the formalization is available at https://doi.org/10.5281/zenodo.XXXXXXX.

## 10.6 Reusing the general layer

`PaperXProb` contains general results that Mathlib lacked (for example mixing covariance inequalities, Fuk–Nagaev or Freedman bounds, matrix Bernstein, a Stein bound for local dependence). For your next paper:
- copy or depend on that library instead of re-proving it;
- consider contributing pieces to Mathlib (the `lean-public-release` skill and the Mathlib contribution guide help).
