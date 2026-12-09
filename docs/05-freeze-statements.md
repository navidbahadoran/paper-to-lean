# 5. Freezing statements: anchors, audits and hashes

> This comes **before** the dependency graph ([06](06-dependency-graph.md)): the graph-building skill takes the frozen anchors as its roots.

The most important protection against a "verified" result that verifies the wrong thing is to **fix the Lean statement of each main theorem before proving it, and to have it checked independently**.

## 5.1 What an anchor is

An anchor is one Lean file in the quarantined library `PaperXAnchor` with:

- the theorem's **statement**, exactly as the paper means it;
- a docstring citing the source (`l.801–824 [thm:recovery]`) and the state (`DRAFT_SORRY` or `PROVED`);
- a proof body that is `sorry` until sealing, then a one-line call to the provider.

Template: [`templates/anchor_TEMPLATE.lean`](../templates/anchor_TEMPLATE.lean).

The definitions the statement uses (the model, the assumptions as structures, the estimator) live in `PaperXModel`. Their files are listed in `anchors.toml` as `[[definition]]` entries and hashed too, so a definition cannot drift under a frozen statement.

## 5.2 The manifest `anchors.toml`

One entry per anchor (template: [`templates/anchors.toml`](../templates/anchors.toml)):

```toml
[[anchor]]
export = "PaperX.thm_recovery"
source_label = "thm:recovery"
source_lines = "801-824"
path = "PaperXAnchor/Recovery.lean"
sha256_normalized = "…"          # python -I scripts/check_anchors.py --hash PaperXAnchor/Recovery.lean
state = "DRAFT_SORRY"            # → "PROVED" at sealing; "SUPERSEDED" if replaced by a _v2
statement_audit = "PASS 2026-12-07 (fresh auditor)"
seal_audit = ""
```

`scripts/check_anchors.py` verifies:
1. every anchor and definition file matches its hash. Line references are normalized before hashing, so remapping line numbers after a patch does not count as a change;
2. every line reference `l.N [label]` in every Lean file points into the labelled unit it names;
3. every anchor's `source_lines` start is inside its `source_label`.

## 5.3 Statement audit

Before an anchor is frozen, a **fresh subagent** with the `lean-statement-audit` skill compares the Lean statement with the LaTeX. It sees only the source and the Lean file, not the orchestrator's reasoning. It classifies every binder (hypothesis):

| Class | Meaning |
|---|---|
| SOURCE | a hypothesis the paper states (an assumption, a rate condition) |
| STANDING | a standing convention of the paper (a probability space, the ranks are positive) |
| TYPING | needed by Lean to make sense of the statement (measurability of the space, a type class) |
| RULED | allowed by an explicit, recorded decision |
| EXCESS | **anything else: a hypothesis the paper does not have** |

The audit passes only with EXCESS = 0 and the conclusion matching. Typical failures it catches:
- a quantifier in the wrong place ("there exists Q" before vs. after "for every minimizer");
- an O_p stated for one fixed sequence when the paper means uniformly;
- an extra hypothesis that is actually the conclusion in disguise;
- a "for some constant" where the paper fixes the constant.

## 5.4 Your review

The agent freezes without waiting for you (that is the point of the independent audit). Still, **read each main theorem's anchor file once**. It is 20–60 lines. You know what the theorem means; check that the Lean says it. If you disagree, tell the agent:

```
Anchor <name> does not match my intent: <what is wrong>. Create a versioned successor <name>_v2 with <fix>, re-run the statement audit, and mark the old one SUPERSEDED with the reason.
```

## 5.5 When a statement is false

Sometimes formalization shows that a lemma, as stated, is false (for example a clause that fails for a degenerate case). The agent then:
1. writes a counterexample in `source/patch_log.md`;
2. patches `paperx_work.tex` with the smallest true statement (MAJOR, or THEOREM if a main theorem is affected);
3. creates `<name>_v2` and marks the old anchor SUPERSEDED.

You see these at the milestone, THEOREM and MAJOR first.
