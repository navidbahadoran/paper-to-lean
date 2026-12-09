# 6. Building the dependency graph

The dependency graph is the map that the agent follows from the paper's main theorems down to Mathlib. This page explains what it is, how it is built (by the `build-proof-dependency-graph` skill), what files come out, and what you should check.

> **Order matters.** The skill builds the graph *beneath already-frozen statements*. So the order is always: **freeze the main theorems' Lean statements (step 5) → build the graph (this step) → prove (step 7)**. The graph's roots are those frozen anchors.

---

## 6.1 What a dependency graph is, by example

Suppose paper X has:

- **Theorem 1**, whose proof uses Lemma A, Lemma B and Assumption 2;
- **Lemma A**, whose proof uses Lemma B, a textbook inequality (Rosenthal) and the definition of the estimator;
- **Lemma B**, whose proof has one substantive step ("Step 2: a union bound over a growing net") and uses Assumption 1;
- **Theorem 2**, which uses Lemma A and an "either-or" argument: it can be proved via Lemma C **or** via a direct computation.

The graph is:

```
thm:main1 ──► lem:A ──► lem:B ──► lem:B#step2 ──► a:one
    │           │         
    │           ├──► ext:rosenthal          (external result: a leaf)
    │           └──► def:estimator          (definition)
    ├──► lem:B
    └──► a:two                              (assumption: a leaf)

thm:main2 ──► lem:A
    └── ROUTES: route:viaC ──► lem:C        (alternative 1)
                route:direct ──► …          (alternative 2; one route suffices)
```

- Arrows point from a result to what its proof **directly** uses ("`NODE -> prerequisite`").
- `DEPS` lists are **AND**: all are needed. Alternatives are **OR**, written as separate `route` nodes.
- **Leaves** are assumptions, definitions with no prerequisites, and external results (which become general-layer Lean work or Mathlib lookups).
- The **closure** (or cone) of a root is everything reachable from it. That is exactly what must be proved for that theorem.

## 6.2 What goes into it

| Kind | What | Example |
|---|---|---|
| `theorem`, `proposition`, `lemma`, `corollary`, `claim` | every labelled result, and named claims | `lem:t1_row_scores` |
| `definition`, `display` | definitions, and displayed formulas that define or are reused | `def:regular`, `eq:sD` |
| `step` | a substantive unnamed step inside a proof: a non-trivial estimate, a construction, a case split, a choice of parameters, a quantifier exchange | `thm:recovery#step3` |
| `application` | applying a conditional lemma where its premises must be discharged | `lem:A#apply-B` |
| `route` | one of several alternative proofs | `thm:main2#route-direct` |
| `external` | a result cited from outside the paper | `ext:fuk_nagaev` |
| `assumption` | a standing assumption, declared in the header | `a:exogeneity` |

**Rule of thumb for steps:** make a step a node if leaving it out would hide something that could fail on its own or would need its own Lean lemma. Routine algebra is not a node.

**Source gaps.** If the paper *uses* a bridge it never proves ("it is standard that …", "by a similar argument"), the graph keeps it as a step with `NOTE: SOURCE_GAP: …`. These are where patches will come from later. Expect several in any long paper.

## 6.3 The files it produces

| File | Content |
|---|---|
| `source/DEPGRAPH.md` | the graph database: one record per node (fields below), plus a generated dashboard section |
| `source/DEPGRAPH_COVERAGE.md` | the inventory: **every** theorem-like environment, definition, labelled display, citation and substantive proof paragraph in the paper, each mapped to node(s) or `EXCLUDED` with a reason |
| `source/depgraph.json` | optional machine-readable export (`--json`), convenient for scripts and status counts |

A node record looks like this:

```text
NODE: lem:t1_row_scores
KIND: lemma
TITLE: Uniform score and moment bounds
STATEMENT_SOURCE: source/paperx_work.tex#lem:t1_row_scores@L3686-L3720
PROOF_SOURCE: source/paperx_work.tex#lem:t1_row_scores@L3721-L3946
CONTRACT_ID: B.t1.row_scores
CONTRACT_VERSION: 1
SOURCE_HYPOTHESES: Assumptions 2-4; 5(i)-(ii); 6
SOURCE_QUANTIFIERS: for every M; uniformly in t (max over t)
SOURCE_CONCLUSION: max_t ||N^-1 sum_i z_it u_it|| = O_p(delta_NT); ...
CONSTANT_SCOPE: c_*, C^* depend only on constants of Assumptions 3 and 5
FROZEN_FILE: -
FROZEN_DECL: -
FROZEN_ANCHOR_ID: -
FROZEN_ABI_SHA256: -
DEPS: lem:t1_conditional_comparison, ext:fuk_nagaev, a:geometry
ROUTES: -
ROUTE_FOR: -
EDGE: lem:t1_conditional_comparison | paperx_work.tex@L3835 | coupling of separated collections
EDGE: ext:fuk_nagaev | paperx_work.tex@L3840 | tail bound for each collection sum
EDGE: a:geometry | paperx_work.tex@L3790 | localization (eq:assumption5_localization)
TOPOLOGY_STATUS: REVIEWED
EXTRACTOR: worker-slice-4
REVIEWER: reviewer-7
LEAN_STATUS: NOT_STARTED
LEAN_REF: -
LEAN_NOTE: -
NOTE: -
```

Every dependency has an `EDGE` line saying **where in the proof** it is used and why. That makes each edge checkable.

## 6.4 How the skill builds it (what the agents actually do)

The skill runs in phases. The orchestrator does the bookkeeping; workers and reviewers are separate subagents.

| Phase | Who | What happens |
|---|---|---|
| **0. Anchors exist** | done in step 5 | the main theorems' Lean statements are frozen and listed in the frozen-anchor manifest |
| **1. Specification** | orchestrator | records the roots (the anchors), the source file and its hash, the standing assumptions, the notation and normalization conventions to watch, what counts as a substantive step, and what is excluded (simulation sections, empirical sections) |
| **2. Inventory** | orchestrator | mechanically lists every theorem-like environment, definition, labelled display, citation and cross-reference into `DEPGRAPH_COVERAGE.md`. Every item must later be mapped or excluded |
| **3. Extraction** | parallel workers, one per slice of the paper (for example one per appendix section) | each reads its slice and returns *packets*: proposed nodes with exact locators, normalized statements (hypotheses, quantifier order, conclusion, constant scope), direct prerequisites with evidence, substantive steps, alternative routes, open questions. Workers do not edit the database |
| **4. Modelling rules** | workers + orchestrator | only direct edges; OR as routes; assumptions and external results as explicit leaves; source gaps marked; proof ingredients never added to a statement's hypotheses |
| **5. Merge** | the orchestrator, as the single writer | merges packets, normalizes IDs, adds `EDGE` records, runs the linter after each wave (duplicate IDs, dangling edges, cycles, uncovered inventory items) |
| **6. Independent review** | fresh reviewers | each node is reviewed by an agent that did not extract it, trying to *refute* it: missing or reversed dependencies, hidden assumptions, wrong quantifier order, OR modelled as AND, edges citing the wrong place. Then one **global adversarial review** of each root's whole closure by an agent that was neither writer nor extractor |
| **7. Validate** | orchestrator | runs the linter with all gates (below) and writes the dashboard |

### The linter

The skill ships `scripts/proof_depgraph.py`. It checks records and topology only: it never reads Lean and cannot judge the mathematics.

```bash
S=.claude/skills/build-proof-dependency-graph/scripts/proof_depgraph.py
python $S --db source/DEPGRAPH.md --manifest source/DEPGRAPH_COVERAGE.md --source-root . \
  --require-reviewed --require-complete-coverage --require-initial-lean-status \
  --require-all-reachable --write-dashboard
python $S --db source/DEPGRAPH.md --manifest source/DEPGRAPH_COVERAGE.md --source-root . \
  --require-reviewed --require-complete-coverage --require-initial-lean-status \
  --require-all-reachable --check
python $S --db source/DEPGRAPH.md --json > source/depgraph.json     # optional export
```

The graph is **ready** only when every root's closure is present, every node feeds a root, every inventory item is mapped or excluded, every node is reviewed, every edge has evidence, there are no cycles or disputes, and the dashboard is current.

## 6.5 The prompt

The kick-off prompt ([`prompts/PROMPTS.md`](../prompts/PROMPTS.md) §1) includes this phase. To run it on its own:

```
Use build-proof-dependency-graph. Roots: the frozen anchors in anchors.toml (<THEOREM LIST>). If the skill's linter needs a frozen-anchor manifest in its own JSON schema, generate source/frozen_manifest.json from anchors.toml and keep the two in sync. Copy the skill's DEPGRAPH.template.md and DEPGRAPH_COVERAGE.template.md to source/DEPGRAPH.md and source/DEPGRAPH_COVERAGE.md. Run phases 1-7: specification, full inventory of source/paperx_work.tex, parallel extraction by slices (at most 3 workers), single-writer merge with EDGE evidence, independent node reviews and one global adversarial review per root, then the linter with --require-reviewed --require-complete-coverage --require-initial-lean-status --require-all-reachable, --write-dashboard and --check. Export source/depgraph.json with --json. Report node and edge counts, closure size per root, external results, SOURCE_GAP nodes and excluded items. Then continue per CLAUDE.md.
```

## 6.6 How long, and what it costs

For a 6,000-line paper with about 40 lemmas, expect about 200–300 nodes and 1–3 hours of agent time. Review is the expensive part, because every node is read twice. It pays off: the review finds wrong quantifier orders and hidden assumptions **before** any Lean is written.

## 6.7 What you should look at (15 minutes)

Open the dashboard section of `source/DEPGRAPH.md` and check:

1. **Closure size per theorem.** This is a rough guide to effort per milestone.
2. **External results.** Each one is either in Mathlib (cheap) or must be built in the general layer (expensive). Examples: Berry–Esseen, matrix Bernstein, a CLT for mixing arrays, Fuk–Nagaev. If one is a major theorem in its own right, consider assuming it as an explicit hypothesis and saying so in the paper.
3. **`SOURCE_GAP` nodes.** Steps the paper uses but never proves. These are your future patches; read them now.
4. **Excluded items.** Results in no theorem's closure are never verified. Decide whether to add anchors for them.
5. **Circularity warnings.** For example, an assumption that refers to a constant fixed by a lemma whose proof uses that assumption. In one real run this was the first THEOREM-severity finding.

You do not need to approve the graph: the agent continues. But a gap or a circularity found here costs minutes to fix; found during proving, it costs hours.

## 6.8 How the graph is used afterwards

- **Planning:** the orchestrator proves nodes in topological order (leaves first), and splits work so that workers get disjoint nodes.
- **Status:** each node's `LEAN_STATUS` / `LEAN_REF` is updated as Lean declarations are proved. `source/status.md` reports "218 of 244 nodes closed".
- **Patches:** when a patch changes a lemma, the graph shows which theorems are affected (everything whose closure contains it).
- **Changes:** after publication, structural corrections are made as append-only `AMEND` records with a reviewer, never as silent edits.
