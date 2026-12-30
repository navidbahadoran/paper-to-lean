# Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `lake build` starts compiling Mathlib (hours) | cache mismatch, or the toolchain does not match the Mathlib tag | `lake exe cache get`; check that `lean-toolchain` equals Mathlib's for that tag |
| `claude` ignores keystrokes in Git Bash | TTY issue on Windows | start with `winpty claude` |
| `object file ... Batteries.olean ... does not exist` after `lake exe cache get` | the cache did not cover a dependency | `lake build Batteries`, then `lake build Mathlib` (both reuse the cache; minutes, not hours) |
| A folder `D:\d\Programming\.elan` appears, or an agent downloads Lean again | `ELAN_HOME` set in the `/d/...` form; Windows programs misread it | `export ELAN_HOME=D:/Programming/.elan` and `export PATH="/d/Programming/.elan/bin:$PATH"` in `~/.bashrc`; delete `D:\d` |
| `MCP startup failed: program not found` (Codex), or `lean-lsp` missing in `/mcp` | `uvx` not on PATH (for example uv installed inside a virtual environment) | install uv system-wide (GUIDE-2, *Warm Lean checks*), open a new terminal, `which uvx` |
| PowerShell: "running scripts is disabled on this system" when installing uv | execution policy | run the installer with `-ExecutionPolicy ByPass` (GUIDE-2, *Warm Lean checks*) |
| Codex shell: `detected dubious ownership` on Mathlib packages | Codex's Windows sandbox runs as another user | harmless; it affects only git commands inside Codex's own shell, not Lean checks or the relay's commits |
| Skill install says "existing skills would be replaced" after cloning the project on another computer (Windows) | Git checked out the skill links as plain text files | `rm -rf .claude/skills .agents/skills` and run the skill install again (GUIDE-2, Steps 8 and 17); do not commit the changed links |
| GitHub emails "CI failed" after you push the project | workflows from `lake new` | `git rm -r .github/workflows`, commit, push |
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
| "Not formalized: X" in a milestone | X is outside the theorem's cone, or is only a remark | decide: verify, label, or move ([10 section 10.3](after-verification.md#claims-outside-the-theorems)) |
| You revised the paper mid-run | the copies are out of sync | finish the current milestone, then rebase (PROMPTS.md, prompt 7) |
