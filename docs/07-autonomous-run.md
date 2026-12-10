# 7. The autonomous run

## 7.1 Launch

```bash
cd $ROOT/paperxlean
claude                 # Windows Git Bash: winpty claude
```
Inside Claude Code:
```
/model opus
```
Then paste the **kick-off prompt** (prompt 1 in [`prompts/PROMPTS.md`](../prompts/PROMPTS.md)). It tells the agent to read `CLAUDE.md`, build the graph, freeze the first theorem's statements and work to the first milestone.

**On Linux or macOS over SSH**, run inside `tmux` so the session survives a disconnect:
```bash
tmux new -s paperx
claude
# detach: Ctrl-b then d      reattach: tmux attach -t paperx
```

## 7.2 What you will see

The orchestrator plans, spawns workers ("Agent: T3 Step 2: linearized reduction"), integrates their files, builds and commits. Typical screens:

| On screen | Meaning | Action |
|---|---|---|
| `✻ Waiting for 2 background agents to finish` | workers are running; the orchestrator resumes when they report | none. Leave the window open; do not type at the prompt |
| `Verifying and committing …`, `lake build …` | integrating a worker's result | none |
| a spinner with a random verb ("Frosting…") | thinking | none |
| `Agent "…" failed: … hit your 5-hour limit · resets 1:50pm` | usage window exhausted | wait for the reset, then resume (7.4) |
| a permission prompt for a command not on your allow list | the agent wants something unusual | read it; allow once or deny |
| the `>` prompt with no "Waiting" line and no milestone file | the orchestrator ended its turn early | type `continue per CLAUDE.md` |
| `source/milestone_<thm>.md` written, then the prompt | milestone reached | your turn: see [08](08-milestones-and-sealing.md) |

## 7.3 Monitoring without disturbing it

From a **second terminal** in the project folder:

```bash
git log --format='%h %ad %s' --date=format:%H:%M -15   # what was finished, and when
sed -n 1,40p source/status.md                          # current campaign, open inputs, running workers
grep -n '^## P-' source/patch_log.md | tail            # latest paper patches
ls source | grep milestone                              # finished theorems
find PaperX PaperXProb -name '*.lean' -mmin -15 | head  # files touched in the last 15 minutes (= active)
```

A healthy run commits every 5–30 minutes. A long gap with no files changing usually means a usage-limit wait or an early end of turn.

## 7.4 Resuming

Everything needed to resume is on disk: the commits, `source/status.md`, `CLAUDE.md`.

- **Same session still open:** paste the resume prompt (prompt 3 or 4 in PROMPTS.md).
- **Session closed, or after a reboot:**
  ```bash
  cd $ROOT/paperxlean
  claude --continue          # Windows Git Bash: winpty claude --continue
  ```
  then paste prompt 3 ("Resume").

### Usage limits

When the window runs out, workers die mid-task. Their partial files stay. After the reset time, paste PROMPTS.md, prompt 4: it tells the orchestrator to check `git status`, keep what builds, discard broken partial files, commit, relaunch the dead workers from where they stopped, and limit parallelism to 2.

### Stopping on purpose

Press `Esc` to interrupt the current step, or type `/exit`. Before a planned stop, you can ask:
```
Write status to source/status.md, commit everything that builds, and stop. I will resume tomorrow.
```

## 7.5 Things you can ask mid-run without derailing it

The orchestrator treats a new message as an instruction. Keep mid-run messages to:
- a correction ("patch set X is already in paperx_work.tex; drop the hold on lemma Y");
- a small add-on, queued for later ("after the current milestone, prove corollary Z as a separate anchor");
- a request for status ("summarize status.md in 5 lines, then continue").

Avoid swapping the source file, renaming labels or changing `CLAUDE.md` during a campaign. Do those at a milestone.

## 7.6 Cost control

- Cap parallel workers at 2–3 in `CLAUDE.md`.
- Keep the orchestrator on Opus. Let it send routine Lean work to Sonnet workers.
- Do not run two orchestrators on the same project.
- Expect hard nodes (concentration inequalities, uniform-in-time bounds, CLTs for dependent data) to take most of the time; mechanical ones go fast.
