# 5. The whole-paper dependency graph

The graph is the map the agent follows to each milestone. It is built **once**, before any Lean is written, with the `build-proof-dependency-graph` skill.

## 5.1 What goes in it

| Node kind | Example | Notes |
|---|---|---|
| `theorem` | `thm:recovery` | the main results, one cone each |
| `lemma` (and proposition, corollary) | `lem:t1_row_scores` | every labelled result |
| `definition` | `def:regular`, `eq:sD` | labelled definitions **and** displayed equations that define objects |
| `assumption` | `a:exogeneity` | each assumption, with its parts |
| `proof_step` | `thm:recovery/step3` | non-trivial steps inside long proofs, especially ones that use a lemma in a non-obvious way |
| `external` | `ext:fuk_nagaev`, `ext:davydov` | results cited from outside: textbooks, other papers, "standard" facts. Each becomes a general-layer node or a Mathlib lookup |

Each node records its `id`, `kind`, intended `layer` (`Prob`, `Model`, `Paper`), `label`, line range, `title`, a one-sentence `statement`, `deps` (the nodes it uses) and `notes`.

The file also records `cones` (for each main theorem, every node it depends on) and an `order` (a topological order for proving).

## 5.2 Prompt

Start Claude Code in the project (`claude`, then `/model opus`) and paste [`prompts/PROMPTS.md`](../prompts/PROMPTS.md) §1 ("Kick-off"). Its first phase is:

```
Use build-proof-dependency-graph on source/paperx_work.tex. Produce source/depgraph.json with every theorem, lemma, proposition, corollary, definition, assumption, non-trivial proof step and external result as nodes; deps as edges; one cone per main theorem (<THEOREM LIST>); a topological order. Also write source/depgraph.md: a readable summary (counts per kind, per cone, external results grouped by topic, anything that looks circular or unused). Do not write Lean yet.
```

## 5.3 What to look at (10 minutes)

Open `source/depgraph.md` and check:

1. **External results.** These are the general-layer work. Is each one a standard result (Mathlib may already have it) or a deep one (it may need a full sub-project)? Examples: a Berry–Esseen bound, a matrix Bernstein inequality, a CLT for dependent arrays.
2. **Circularity.** For example, an assumption that refers to a constant defined in a lemma whose proof uses that assumption. In one real run this was the first THEOREM-severity patch.
3. **Unused results.** Lemmas in no theorem's cone are never verified. Decide whether you want them checked (add an anchor) or whether they are illustrative.
4. **Cone sizes.** These give a rough guide to effort per milestone.

You do not need to approve the graph; the agent continues. But a circularity or a missing assumption found here is cheap to fix now.
