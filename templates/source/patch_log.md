# Patch log for `source/paperx_work.tex`

`paperx_work.tex` started as a byte copy of `paperx_frozen.tex` on <date> (<N> lines). Each entry
gives an id, location, exact FIND/REPLACE, the reason, the Lean declarations affected and a
severity (MINOR, MAJOR, THEOREM; see `CLAUDE.md`).

---

## P-001 — <SEVERITY> — <short title>

- **Where:** `<label>`, l.<N> [<label>].
- **FIND:** `<exact text, unique in the file>`
- **REPLACE:** `<exact text>`
- **Reason:** <what was wrong or missing; counterexample or the missing step; why this is the
  smallest true repair>.
- **Why <SEVERITY>:** <for MAJOR/THEOREM: which statement changes and how>.
- **Lean:** `<declarations>` (`<files>`).
