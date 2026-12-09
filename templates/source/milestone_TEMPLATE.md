# Milestone: <Theorem n> (`<label>`), <date>

`<export>` is proved: there is no `sorry` in its dependency cone, and its axioms are
`propext`, `Classical.choice` and `Quot.sound` only. Sealed at commit <hash>; the statement is
unchanged from the audited freeze (<hash>).

## 1. Statement: Lean and `paperx_work.tex`

**Paper** (`paperx_work.tex` l.<a>–<b> [<label>]):

> <quoted statement>

**Lean** (`<anchor file>`):

```lean
<statement>
```

| Paper | Lean |
|---|---|
| <Assumption k> | `<binder>` |
| <rate condition> | `<binder>` |
| <conclusion, in words> | `<Lean form>` |

Statement audit: <verdict, date>.

## 2. Patches since the last milestone

THEOREM and MAJOR first: <list with ids and one line each, or "None">.

## 3. Built in the general layer

<modules and main results, one line each>

## 4. Build, axioms, replay, audit

- `lake build …`: green.
- `python -I scripts/check_anchors.py`: <output>.
- `#print axioms <export>`: `[propext, Classical.choice, Quot.sound]`.
- Kernel replay: <n> constants replayed into an empty environment: OK.
- Seal diff: proof body, docstring state line, one import.
- Independent seal audit: **PASS**. Binders: SOURCE <a> / STANDING <b> / TYPING <c> / RULED <d> / EXCESS 0.

## 5. Unused hypotheses and extra strength

<e.g. "Assumption 1 is not used by the provider"; "holds for every minimizer">

## 6. Open items

- Not formalized: <items, and why the theorem does not need them>.
- Next milestone: <theorem>.
