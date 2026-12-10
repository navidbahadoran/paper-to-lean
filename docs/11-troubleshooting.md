# 11. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `lake build` starts compiling Mathlib (hours) | cache mismatch, or the toolchain does not match the Mathlib tag | `lake exe cache get`; check that `lean-toolchain` equals Mathlib's for that tag |
| `claude` ignores keystrokes in Git Bash | TTY issue on Windows | start with `winpty claude` |
| Login "expired" or loops | stale login | run `/login` again inside Claude Code; complete it in the browser within a few minutes |
| The agent stops after every progress report | missing "Do not end your turn early" rule | add that section to `CLAUDE.md`; type `continue per CLAUDE.md` |
| The prompt is back, no "Waiting for agents" line, no milestone | the orchestrator ended its turn early | `continue per CLAUDE.md` |
| `Agent … failed: hit your 5-hour limit` | usage window exhausted | wait for the reset time shown; paste PROMPTS.md, prompt 4 |
| Hours with no commits but files changing | a hard node; a worker on its second or third attempt | let it run; check `source/decisions.md` for a recorded route change |
| Hours with no commits and no files changing | usage-limit wait, or a session that ended | check the terminal; resume |
| The agent holds a lemma "until patch set N" | it does not know you already applied N to its working copy | tell it so explicitly; ask it to drop the hold |
| `check_anchors.py`: hash mismatch | an anchor or definition file changed beyond line references | the agent must restore it, or create a `_v2` successor with a new audit |
| `check_anchors.py`: `l.N should carry [label]` | lines shifted after a patch | the agent remaps the references (routine) |
| Git: `.lock` files, "File exists" | an interrupted git command | remove `.git/index.lock` (after making sure no git process is running) |
| The agent asks to read files outside the project | it wants your manuscript or another repository | deny, unless you meant it; give it a copy inside `source/` |
| A permission prompt for an odd command | not on the allow list | read it; allow once. Do not widen the allow list for one-off commands |
| An auditor FAILs a statement | a mismatch with the paper | normal. The agent fixes the statement or patches the paper, and re-audits |
| A worker proves a lemma under an extra hypothesis | it took a shortcut | the seal audit catches EXCESS binders. Ask for the hypothesis to be discharged |
| "Not formalized: X" in a milestone | X is outside the theorem's cone, or is only a remark | decide: verify, label, or move ([10 section 10.3](10-after-verification.md#103-claims-outside-the-theorems)) |
| You revised the paper mid-run | the copies are out of sync | finish the current milestone, then rebase (PROMPTS.md, prompt 7) |
