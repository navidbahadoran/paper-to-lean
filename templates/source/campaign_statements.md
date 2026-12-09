# CURRENT CAMPAIGN: freeze the statements of the main theorems

Read CLAUDE.md and follow it.
1. Use lean-project-architecture to plan the modules of the four libraries. Write the model, the definitions and the assumptions of the paper in the Model library.
2. Write one anchor file per main theorem in the Anchor library: the exact statement, with `sorry` as the proof.
3. Audit each one with a fresh lean-statement-audit subagent (Codex: a fresh pass with no memory of writing it). Record it in anchors.toml with its hash. Run `python -I scripts/check_anchors.py`.
4. Write source/milestone_statements.md: for each main theorem, the LaTeX statement and the Lean statement side by side, the audit verdict, and every choice you made in translating it (types, quantifiers, what "for all n large enough" became).

Then stop. The author reviews the statements before any proving starts.
