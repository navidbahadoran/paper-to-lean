# 12. FAQ: things a new user should know

## Before you start

**Do I need to know Lean?**
No, but it helps to read a Lean *statement*. You must be able to check that the frozen statement of each main theorem says what your theorem says. Section "Reading a Lean statement" below gives what you need. You never have to read or write the proofs.

**What computer do I need?**
- **Disk:** about 10 GB free (Mathlib with its compiled cache is about 5 GB, plus your project's build files).
- **Memory:** 16 GB RAM or more is recommended; Lean builds of large files are memory-hungry.
- **Operating system:** Windows (with Git Bash), macOS or Linux.
- The computer must stay **on and awake** while the agent runs. On a laptop, plug it in and turn off sleep.

**How much does it cost?**
It needs a paid Claude plan with high usage; a Max plan is recommended. A long paper uses the allowance heavily. Expect to hit the rolling usage limit on long days and to wait for resets. Nothing is lost when that happens. Check current plans at <https://support.claude.com>. The relay (Path 2) also needs a ChatGPT plan with Codex, and optionally Google AI Pro or Ultra for Gemini; it uses whichever has allowance left.

**How long does it take?**
Setup takes half a day, once. Then each main theorem takes roughly 3–12 hours of agent time, plus waits for usage resets, plus 15–60 minutes of your time at each milestone. A five-theorem, 6,000-line paper takes a few days.

**My paper is unpublished. Is it safe to give it to the agent?**
The agent sends your paper's text to its provider's servers to process it: Anthropic for Claude Code, OpenAI for Codex, Google for Gemini. Read the data-use terms of each plan you use and decide accordingly. The Lean project stays on your computer unless you push it somewhere; keep the GitHub repository **private** until publication.

**Do my co-authors need to agree?**
Yes, before you change the manuscript and before you publish the Lean project. Patches to the paper and statement upgrades are joint decisions. Check your target journal's policy on disclosing AI assistance.

**What kinds of papers does this work for?**
Any paper whose main results are precise mathematical theorems with proofs: econometrics, statistics, probability, analysis, optimization, combinatorics. It works best when the paper's tools are standard mathematics (Mathlib covers a lot). It is slower when the paper relies on deep outside results that Mathlib lacks (some CLTs for dependent data, empirical-process theory, advanced PDE estimates): those must be proved first, in the general layer. Simulations, empirical sections and informal remarks are not verified.

## During the run

**Can I use my computer while it runs?**
Yes. Leave the Claude Code window alone, and don't edit files inside the project folder.

**Can I edit my paper while it runs?**
Edit your **own** manuscript freely (Overleaf, say). Never edit `source/paperx_frozen.tex` or `source/paperx_work.tex`. At the next milestone you can bring your changes in with the rebase prompt (PROMPTS.md, prompt 7).

**The agent changed my paper. Is that a problem?**
It changes only its own copy, `source/paperx_work.tex`, and logs each change. Your manuscript changes only when you carry the patches over (Part D of either guide: [GUIDE-1-INTERACTIVE.md](GUIDE-1-INTERACTIVE.md), [GUIDE-2-RELAY.md](GUIDE-2-RELAY.md)).

**What do MINOR, MAJOR and THEOREM mean?**
- **MINOR:** a missing step, citation or constant inside a proof.
- **MAJOR:** a lemma's statement changes, or a proof uses an assumption it did not cite.
- **THEOREM:** a main theorem's hypotheses or conclusion change.

THEOREM patches are rare and always need your decision.

**It found an error in my paper. Is my result wrong?**
Usually not. Most findings are gaps in a proof that can be repaired: a step that needs one more line, a bound that holds by a slightly different argument. A THEOREM patch means the statement itself needed a change (for example a constant that was defined circularly). The agent always looks for the smallest true repair, and it says so if a statement is false.

**What if a statement is really false?**
The agent writes `source/blocker.md` with a counterexample and stops. You decide how to change the theorem.

## Results

**What exactly is "verified"?**
For each main theorem:
- the Lean statement was checked against your LaTeX by an independent auditor;
- the proof compiles with no `sorry`;
- it uses only Lean's three standard axioms;
- Lean's kernel re-checked every step;
- a second independent auditor confirmed that nothing was weakened at the end.

What is **not** covered: whether the Lean statement is the formalization you intended. The auditors check this, but you should also read the statements. Claims outside the main theorems are also not covered.

**It says a hypothesis is "unused". Can I drop it?**
Not automatically. It may be needed to derive another hypothesis that the statement assumes directly, or needed by a later theorem. See [08 section 8.4](08-milestones-and-sealing.md#84-reading-unused-hypothesis-correctly).

**It proved something stronger than my theorem. Should I change the paper?**
Often yes, if it is short to state: "for any minimizer" instead of "the estimator", a unique limit, explicit constants. See [10 section 10.1](10-after-verification.md#101-upgrading-the-papers-statements).

## Reading a Lean statement

A frozen statement looks like this (simplified):

```lean
theorem thm_main1 (X : Model Ω) (μ : Measure Ω) [IsProbabilityMeasure μ]
    (hA1 : X.Moments μ p) (hA2 : X.Mixing μ c) (hA3 : X.Identification μ)
    (hrate : X.Rate r) :
    TendstoInProbability μ (fun n => X.estimator n) X.truth := by
  exact …
```

How to read it:
- `theorem thm_main1` is the name.
- Everything in parentheses before the colon is a **hypothesis** or a **parameter**. `(hA2 : X.Mixing μ c)` means "assume Assumption 2 holds". Check that **every** hypothesis corresponds to something in your theorem, and that none is missing.
- Square brackets, like `[IsProbabilityMeasure μ]`, are technical conditions (here: μ is a probability measure).
- After the colon comes the **conclusion**. Names like `TendstoInProbability` and `X.estimator` are defined in Mathlib or in the Model library; their docstrings say what they mean in words ("the estimator converges in probability to the true value").
- `:= by exact …` is the proof. You can ignore it.

The milestone report puts a **table** next to the statement, mapping each paper hypothesis to its Lean name. Use that table. When unsure, ask Claude: "Explain the Lean statement of `thm_main1` line by line, and say where each part appears in the LaTeX."
