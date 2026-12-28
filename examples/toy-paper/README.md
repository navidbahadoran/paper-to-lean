# Toy paper: try the whole pipeline in about two hours

Before you run the workflow on your own paper, run it once on this one-page paper,
[`toy.tex`](toy.tex): one assumption, one lemma, two theorems about least squares.
If the toy run reaches its milestones, your computer, agents and project setup work,
and you have seen every stage once: statements, review, dependency graph, proof, milestone report.

| | |
|---|---|
| Agent time | about 1–2 hours in total (a small part of a usage window) |
| Your time | about 1 hour, mostly the setup in Part B |
| What it checks | the install, Mathlib, the skills, the standing rules, and (relay) all agents |

## How to run it

Follow your guide ([interactive](../../docs/GUIDE-1-INTERACTIVE.md) or [relay](../../docs/GUIDE-2-RELAY.md)) exactly as written, with these values:

| In the guide | Use |
|---|---|
| project folder (`paperxlean`) | `toylean` |
| library prefix (`PaperX`) | `Toy` (libraries `ToyProb`, `ToyModel`, `Toy`, `ToyAnchor`) |
| file stem (`paperx`) | `toy` |
| "Put your paper in" | `cp ../paper-to-lean/examples/toy-paper/toy.tex source/toy_frozen.tex` then `cp source/toy_frozen.tex source/toy_work.tex` |
| theorem list in `CLAUDE.md` | `Theorem 1 (thm:normal), Theorem 2 (thm:ls)` |
| assumption list | `Assumption 1 (a:rank)` |
| general layer | `linear algebra: matrix rank, inverses, quadratic forms` |
| parallel workers | `1` |

Then run the stages: statements, dependency graph, Theorem 1, Theorem 2.

## What you should see

**After the statements stage** (`source/milestone_statements.md`): two anchor files in `ToyAnchor/`, each audited PASS. The Lean statements will look roughly like this (for orientation only; the agent's exact form will differ):

```lean
theorem normal_equations {n k : ℕ} (X : Matrix (Fin n) (Fin k) ℝ) (y : Fin n → ℝ)
    (hX : X.rank = k) :
    let β := (Xᵀ * X)⁻¹ *ᵥ (Xᵀ *ᵥ y)
    Xᵀ *ᵥ (y - X *ᵥ β) = 0 := by
  sorry

theorem least_squares {n k : ℕ} (X : Matrix (Fin n) (Fin k) ℝ) (y : Fin n → ℝ)
    (hX : X.rank = k) (b : Fin k → ℝ) :
    let β := (Xᵀ * X)⁻¹ *ᵥ (Xᵀ *ᵥ y)
    (y - X *ᵥ β) ⬝ᵥ (y - X *ᵥ β) ≤ (y - X *ᵥ b) ⬝ᵥ (y - X *ᵥ b) ∧
    ((y - X *ᵥ β) ⬝ᵥ (y - X *ᵥ β) = (y - X *ᵥ b) ⬝ᵥ (y - X *ᵥ b) ↔ b = β) := by
  sorry
```

Practise the review on them: is `X.rank = k` what Assumption 1 says? Does `⬝ᵥ` (dot product) give `‖·‖²`? Is the "if and only if" in Theorem 2 kept?

**After the dependency graph:** a handful of nodes: the assumption, the definition of $\hat\beta$, Lemma 1, the two theorems and their proof steps, and the Mathlib facts they use.

**After each theorem** (`source/milestone_thm_normal.md`, `source/milestone_thm_ls.md` or similar): the theorem sealed (no `sorry`, only `propext`, `Classical.choice`, `Quot.sound`), and the patch log.

**A patch to look for.** The last step of the proof of Theorem 2 ("that is, if and only if $b=\hat\beta$") uses Assumption 1 without saying so: $X(\hat\beta-b)=0$ gives $b=\hat\beta$ only because the columns of $X$ are linearly independent. Expect the agent to log a MINOR patch that adds this step to `toy_work.tex`. That is what the patch log looks like on your own paper.

## Afterwards

Delete the `toylean` folder, or keep it as a reference. Set up your own paper in a new project as in Part B; the toolkit, skills and shared Mathlib are reused.
