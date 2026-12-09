# Step by step: verify the theorems of your paper X in Lean

Follow the steps in order. Each step says **what to do**, the **exact command**, and **what you should see**. Do not skip the checks.

- Commands are for a terminal: **Git Bash** on Windows, **Terminal** on macOS or Linux. Where they differ, both are given.
- Replace `paperx` with a short name for your paper: lowercase letters and digits only, with no spaces or hyphens (for example `growthpaper`).
- *As of December 2026.* If a command fails, check the linked official page; install commands change over time.

---

## Part A — One-time setup of your computer (about 1–2 hours)

### Step 1. Create a working folder

Everything (tools, toolkit, your Lean projects) goes in one folder.

**Windows:** in File Explorer, create `D:\Programming` (or `C:\Programming`). In Git Bash this folder is `/d/Programming`.
**macOS/Linux:**
```bash
mkdir -p ~/programming
```

From now on this folder is called **ROOT**. Remember it.

### Step 2. Install Git

- **Windows:** download from <https://git-scm.com/download/win> and install with the default options. This also installs **Git Bash**. From now on, open "Git Bash" from the Start menu whenever a step says "open a terminal".
- **macOS:** open Terminal and run `xcode-select --install`.
- **Linux:** `sudo apt install git` (or your distribution's package manager).

Check, in a new terminal:
```bash
git --version
```
✅ You should see something like `git version 2.4x`.

Tell Git who you are (once):
```bash
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
```

### Step 3. Install Python (3.11 or newer)

- **Windows:** <https://www.python.org/downloads/>. In the installer, **tick "Add python.exe to PATH"**.
- **macOS:** <https://www.python.org/downloads/>, or `brew install python`.
- **Linux:** usually already installed; otherwise `sudo apt install python3`.

Check:
```bash
python --version        # Windows
python3 --version       # macOS/Linux
```
✅ `Python 3.11` or higher.

### Step 4. Install Node.js (needed to install Claude Code)

Download the **LTS** version from <https://nodejs.org> and install it with the default options.

Check:
```bash
node --version
```
✅ `v20` or higher.

### Step 5. Install Lean (through elan)

Optional but recommended: keep Lean inside ROOT. Run this first, and **add the same line to the end of your `~/.bashrc`** (Windows Git Bash) or `~/.zshrc` (macOS) so it is permanent:
```bash
export ELAN_HOME=/d/Programming/.elan        # Windows (adjust the drive)
export ELAN_HOME=$HOME/programming/.elan     # macOS/Linux
```

Install:
```bash
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh -s -- -y --default-toolchain none
```
**Close the terminal and open a new one.** Check:
```bash
elan --version
```
✅ `elan 4.x` or similar. If "command not found": see <https://lean-lang.org/install/>.

### Step 6. Install Claude Code

```bash
npm install -g @anthropic-ai/claude-code
claude --version
```
✅ A version number. If this fails, use the installer on <https://docs.claude.com/en/docs/claude-code/setup>.

### Step 7. Get a Claude plan and log in

1. You need a paid plan with high usage. A **Max** plan is recommended for long runs (<https://claude.ai>, Settings → Billing; see <https://support.claude.com> for current plans).
2. In the terminal, run:
   ```bash
   claude
   ```
   (Windows: if typing does nothing, close it with Ctrl+C and run `winpty claude` instead.)
3. Follow the login link in your browser and approve.
4. Type `/exit` to leave.

✅ Next time you run `claude`, it opens without asking you to log in.

### Step 8. Clone the toolkit and the skills

```bash
cd /d/Programming            # Windows; macOS/Linux: cd ~/programming
git clone https://github.com/navidbahadoran/paper-to-lean.git
git clone https://github.com/scottnarmstrong/LeanAutoformalizationSkills.git
mkdir -p lean-common
ls
```
✅ You see `paper-to-lean`, `LeanAutoformalizationSkills`, `lean-common`.

- `paper-to-lean` is this toolkit. You copy from it; you never work inside it.
- `LeanAutoformalizationSkills` contains the agent skills. Do not move or delete it later: projects link to it.
- `lean-common` will hold one shared copy of Mathlib.

**Part A is done.** You never repeat it on this computer.

---

## Part B — Create the project for paper X (about 45 minutes)

### Step 9. Create the Lean project

```bash
cd /d/Programming            # Windows; macOS/Linux: cd ~/programming
lake new paperxlean math
cd paperxlean
ls
```
✅ You see `lakefile.toml`, `lean-toolchain` and a few other files.

### Step 10. Choose and pin the Mathlib version

1. List the recent Mathlib versions:
   ```bash
   git ls-remote --tags https://github.com/leanprover-community/mathlib4 | grep -o 'v4\.[0-9]*\.[0-9]*$' | sort -V | tail -5
   ```
   Pick the **last line**, for example `v4.37.0`. Below it is called `TAG`.
2. Set the matching Lean version:
   ```bash
   TAG=v4.37.0          # ← put your tag here
   curl -sL https://raw.githubusercontent.com/leanprover-community/mathlib4/$TAG/lean-toolchain > lean-toolchain
   cat lean-toolchain
   ```
   ✅ It prints something like `leanprover/lean4:v4.37.0`.
3. Replace the project's `lakefile.toml` with the template:
   ```bash
   cp ../paper-to-lean/templates/lakefile.toml lakefile.toml
   ```
4. Open `lakefile.toml` in any text editor (Notepad, VS Code) and change:
   - `name = "paperxlean"` → your project name;
   - `rev = "<mathlib tag, e.g. v4.xx.0>"` → `rev = "v4.37.0"` (your TAG);
   - every `PaperX` → your library prefix, for example `GrowthPaper` (4 places, plus the `globs` line).

   Save.

### Step 11. Download Mathlib

```bash
lake update
lake exe cache get
```
✅ The first command downloads Mathlib's source (a few minutes); the second downloads the compiled files (a few minutes). If `lake exe cache get` says files are missing, run it again.

### Step 12. Create the four libraries

Replace `PaperX` with your prefix:
```bash
P=PaperX                      # ← your prefix, e.g. GrowthPaper
for L in ${P}Prob ${P}Model ${P} ${P}Anchor; do mkdir -p $L; printf 'import Mathlib\n' > $L.lean; done
rm -rf Paperxlean Paperxlean.lean Main.lean   # sample library that lake new created (named after your project, first letter capital)
lake build ${P}Prob ${P}Model ${P}
```
✅ It ends with `Build completed successfully`. It should take about a minute. If it starts compiling thousands of Mathlib files, stop it (Ctrl+C) and redo Step 11.

### Step 13. Copy the helper files from the toolkit

```bash
mkdir -p source scripts
cp ../paper-to-lean/scripts/*.py scripts/
cp ../paper-to-lean/templates/source/*.md source/
cp ../paper-to-lean/templates/anchors.toml .
cp ../paper-to-lean/templates/CLAUDE.md .
ls source scripts
```
✅ `source/` has `patch_log.md decisions.md status.md milestone_TEMPLATE.md`; `scripts/` has `check_anchors.py texlabels.py patch_hunks.py`.

### Step 14. Install the skills into the project

```bash
python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project . --dry-run
python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project .
ls .claude/skills
```
(macOS/Linux: `python3` instead of `python`.)
✅ You see about 12 folders: `lean-workflow`, `lean-orchestrator`, `lean-statement-audit`, `build-proof-dependency-graph`, …

### Step 15. Put your paper in

1. Make sure your paper is **one `.tex` file** containing everything, appendices included. If it uses `\input{…}`, combine it first (for example `latexpand main.tex > paperx.tex`).
2. Make sure every theorem, lemma, assumption and definition has a `\label{…}`.
3. Copy it in twice:
   ```bash
   cp /path/to/your/paperx.tex source/paperx_frozen.tex
   cp source/paperx_frozen.tex source/paperx_work.tex
   ```
   (Windows example: `cp /c/Users/you/Downloads/paperx.tex source/paperx_frozen.tex`. From Overleaf: Menu → Download → Source, unzip, use the main `.tex`.)

✅ `ls source` shows `paperx_frozen.tex` and `paperx_work.tex`.

### Step 16. Write the standing rules (`CLAUDE.md`)

**What it is.** `CLAUDE.md` is a plain-text file in the project folder. Claude Code reads it automatically at the start of **every** session, including after a crash or a restart. It holds the rules that let the agent run for hours without asking you anything:

| Section of `CLAUDE.md` | What it tells the agent |
|---|---|
| Goal | which paper, which theorems, which assumptions are allowed |
| Your own copy of the paper | work only on `source/paperx_work.tex`; fix wrong proof steps there yourself, and log each fix with a severity (MINOR / MAJOR / THEOREM) |
| Faithfulness check | before freezing a Lean statement, a fresh auditor must confirm it matches the paper; never weaken a frozen statement |
| Layers | the four libraries (general mathematics → model → proofs → frozen statements) and which may import which |
| Workflow | statements first, then the dependency graph, then proofs bottom-up; build and check after each worker; commit after each green build |
| Models | Opus as the main agent; Opus or Sonnet for workers; how many workers in parallel |
| Sealing | the exact checks that turn "it builds" into "verified" |
| Stop only at milestones | stop when a whole theorem is proved and write a report, not before |
| Do not end your turn early | keep waiting for workers instead of stopping after a progress report |

You do not write it from scratch: the template from Step 13 already contains all of this. You only fill in the parts specific to your paper.

**Option 1: let Claude fill it in (recommended).** Start Claude Code in the project (`claude`, or `winpty claude` on Windows), then paste:

```
Read source/paperx_work.tex. Then fill in every <...> placeholder in CLAUDE.md and anchors.toml for this paper: project name, paper name, library prefix <your prefix>, the .tex file stem, the main theorems in order with their \label, the assumptions, and the kinds of general mathematics the proofs need (from the cited external results). Use 3 parallel workers. Delete the template comment block. Show me the filled-in Goal paragraph, theorem list and assumption list, and change nothing else in the files.
```

Check what it shows you, especially the **theorem list and its order**. Then type `/exit`.

**Option 2: by hand.** Open `CLAUDE.md` in a text editor and replace every `<...>`:

| Placeholder | Example |
|---|---|
| `<paperxlean>` | `growthpaperlean` |
| `<Paper X>` | `the growth paper (Smith & Lee, 2026)` |
| `<PaperX>` | `GrowthPaper` |
| `<paperx>` | `growthpaper` (the stem of the two `.tex` files) |
| `<THEOREM LIST>` | `Theorem 1 (thm:consistency), Theorem 2 (thm:clt), Theorem 3 (thm:bootstrap)` |
| `<ASSUMPTION LIST>` | `Assumptions 1–5` |
| `<GENERAL LAYER>` | `martingale CLT, mixing inequalities, matrix concentration` |
| `<3>` | `3` (parallel workers; use `2` to stretch your usage allowance) |

Delete the comment block at the top and save. In `anchors.toml` set `source`, `frozen_source`, `toolchain`, `mathlib` and the four library names in `scan`, and delete the example `[[anchor]]` and `[[definition]]` entries (the agent adds the real ones).

**Theorem order.** Put first the theorem whose lemmas the others reuse (usually consistency or recovery). The agent proves the theorems in this order and stops after each one.

More detail: [04-standing-rules.md](04-standing-rules.md).

### Step 17. Save everything in Git

```bash
printf '.lake/\n__pycache__/\n.claude/settings.local.json\n' >> .gitignore
git init
git add -A
git commit -m "Project for paper X: Mathlib pin, layers, helper files, source"
```
✅ The commit succeeds. (Optional: create a **private** repository on GitHub and push.)

**Part B is done.**

---

## Part C — Run the agent (hours to days; you check in occasionally)

### Step 18. Start Claude Code in the project and set the model

```bash
cd /d/Programming/paperxlean       # macOS/Linux: cd ~/programming/paperxlean
claude                             # Windows, if needed: winpty claude
```
Inside Claude Code, type:
```
/model opus
```
✅ It confirms the model.

### Step 19. Allow the commands it needs (once per project)

Inside Claude Code, type `/permissions`. Choose **Allow** → **Add rule**, and add these three rules one by one:
```
Bash(lake:*)
Bash(git:*)
Bash(python:*)
```
(macOS/Linux: also `Bash(python3:*)`.) When asked where to save, choose **Project settings (local)**. Press Esc to leave the menu.

✅ The agent can now build, commit and run the checker without asking each time. Everything else still asks.

### Step 20. Freeze the Lean statements of your main theorems

Paste into Claude Code:

```
Read CLAUDE.md and follow it. Phase 1: use lean-project-architecture to plan the modules of the four libraries, and write the model, the definitions and the assumptions of the paper in the Model library. Phase 2: write one anchor file per main theorem in the Anchor library (the exact statement, with `sorry` as the proof). Audit each one with a fresh lean-statement-audit subagent, record it in anchors.toml with its hash, and run scripts/check_anchors.py. Stop after Phase 2 and show me each main theorem's Lean statement next to the LaTeX statement.
```

✅ After 1–3 hours it shows you each theorem in Lean next to your LaTeX. **Read them.** This is the one place where your judgement matters most: a proof of the wrong statement is worthless. If one is wrong, say what is wrong; the agent makes a corrected version and re-audits it.

### Step 21. Build the dependency graph

The dependency graph lists every result, definition, assumption, proof step and outside result the paper uses, and which uses which. The agent follows it from your theorems down to Mathlib. You do not draw it yourself: **Claude builds it with the `build-proof-dependency-graph` skill**, which was installed in Step 14. That skill comes with a checker script, `proof_depgraph.py`.

Paste:

```
Use build-proof-dependency-graph, with the frozen anchors from anchors.toml as roots. If the skill's checker needs a frozen-anchor manifest in its own JSON format, generate source/frozen_manifest.json from anchors.toml. Copy the skill's DEPGRAPH.template.md and DEPGRAPH_COVERAGE.template.md to source/DEPGRAPH.md and source/DEPGRAPH_COVERAGE.md. Run all phases: specification, full inventory of source/paperx_work.tex, parallel extraction by slices, a single writer merging with EDGE evidence, independent reviews of every node, and one global adversarial review per theorem. Then run the skill's checker with --require-reviewed --require-complete-coverage --require-initial-lean-status --require-all-reachable, first with --write-dashboard and then with --check. Export source/depgraph.json with --json. Report node and edge counts, the closure size per theorem, the external results, the SOURCE_GAP nodes and the excluded items. Then stop.
```

✅ After 1–3 hours it reports the counts and the checker passes. You can run the checker yourself:
```bash
python .claude/skills/build-proof-dependency-graph/scripts/proof_depgraph.py --db source/DEPGRAPH.md --manifest source/DEPGRAPH_COVERAGE.md --source-root . --check
```
✅ No errors.

**Spend 15 minutes on the report.** Look at:
- **External results.** Each is either in Mathlib (cheap) or must be proved from scratch (expensive). A very deep one (a full CLT for dependent data, say) may deserve a decision now.
- **`SOURCE_GAP` nodes.** Steps your paper uses but never proves. These are where corrections will come from.
- **Excluded items.** Results that no main theorem uses are never checked. Add them as extra theorems if you want them checked.

More detail, with an example graph: [06-dependency-graph.md](06-dependency-graph.md).

### Step 22. Start proving

Paste:

```
Continue per CLAUDE.md: prove the first theorem in the list, bottom-up through its closure in the dependency graph, with parallel workers, until its milestone. Do not stop before the milestone except as CLAUDE.md allows.
```

✅ The agent plans, starts workers ("Agent: …"), builds, commits. From here on it runs by itself until the theorem is finished.

### Step 23. Leave it running

- Leave the terminal window open. Do not type at the `>` prompt while it shows `Waiting for … background agents`.
- Your computer must stay on and awake. On Windows: Settings → System → Power → Sleep: Never, while it runs.

### Step 24. Check progress (from a second terminal)

Open a **second** Git Bash or Terminal window:
```bash
cd /d/Programming/paperxlean
git log --format='%h %ad %s' --date=format:%H:%M -10    # what got finished, and when
sed -n 1,30p source/status.md                           # where it is now
ls source | grep milestone                              # finished theorems
```
✅ New commits appear every 5–30 minutes while it works.

### Step 25. If it stops: what to type

| You see | Type in Claude Code |
|---|---|
| `hit your 5-hour limit · resets 1:50pm` | wait until that time, then paste **PROMPTS.md §4** |
| the `>` prompt, no "Waiting…" line, no new milestone file | `continue per CLAUDE.md` |
| you closed the window or restarted the computer | in the project folder: `claude --continue` (Windows: `winpty claude --continue`), then paste **PROMPTS.md §3** |
| a question about a permission | read it; answer Yes for a normal build or check command, No for anything unexpected |

### Step 26. When a theorem is finished (milestone)

The agent writes `source/milestone_<theorem>.md` and stops. Then:

1. Open that file. Read:
   - the **statement table** (does the Lean statement say what your theorem says?);
   - the **patches**, THEOREM and MAJOR first;
   - "**Unused hypotheses and extra strength**".
2. Optionally verify yourself:
   ```bash
   lake build
   python scripts/check_anchors.py
   ```
   ✅ Both report success.
3. Go to Part D to carry the patches into your paper.
4. Send the agent on: paste **PROMPTS.md §5** with your decisions.

---

## Part D — Bring the fixes into your real paper (15 minutes per milestone)

### Step 27. Get the exact changes

1. Download the current version of your manuscript as `MANUSCRIPT.tex` into the project folder (Overleaf: Menu → Download → Source).
2. Run:
   ```bash
   python scripts/patch_hunks.py source/paperx_frozen.tex source/paperx_work.tex MANUSCRIPT.tex
   ```
✅ It prints, for example, `12 hunks: {'APPLY': 10, 'DONE': 2, 'MISSING': 0}` and writes `source/patch_hunks.md`.

### Step 28. Apply them

Open `source/patch_hunks.md`. For each **APPLY** item:
- **Overleaf:** turn on Review → Track changes; press Ctrl+F; paste the FIND text; replace it with the REPLACE text.
- **Local LaTeX:** or let the script do all of them:
  ```bash
  python scripts/patch_hunks.py source/paperx_frozen.tex source/paperx_work.tex MANUSCRIPT.tex --apply MANUSCRIPT_patched.tex
  ```

Recompile. ✅ No errors.

THEOREM and MAJOR patches: discuss with your co-authors first ([09-patches-back-to-paper.md](09-patches-back-to-paper.md#93-what-to-apply-and-what-to-discuss-first)).

### Step 29. Repeat Parts C and D for each theorem

After the last milestone, see [10-after-verification.md](10-after-verification.md): statement upgrades, publishing the Lean project, and a DOI.

---

## Part E — Optional: add Codex and let it run unattended (the relay, about 30 minutes)

Without this part you run one agent (Claude Code) and restart it yourself when it hits its usage limit. With it, a script called the **relay** runs Claude Code and OpenAI Codex in turn, switches to the other one when one hits its limit, and stops by itself when the theorem is finished. You can still run either agent by hand whenever you want (*interactive mode*). Background: [14-interactive-or-relay.md](14-interactive-or-relay.md).

### Step 30. Install Codex and log in (once per computer)

You need a ChatGPT or OpenAI plan that includes Codex.
```bash
npm install -g @openai/codex
codex --version
```
✅ It prints a version number.

### Step 31. Open Codex once in the project and trust it

```bash
cd /d/Programming/paperxlean       # macOS/Linux: cd ~/programming/paperxlean
codex
```
Log in when asked. When Codex asks whether to **trust this folder**, choose **Yes** (Codex reads the project settings only in trusted folders). Then type `/exit`.

### Step 32. Run the setup script (one command)

Still in the project folder:
```bash
bash ../paper-to-lean/scripts/setup_relay.sh
```
It copies everything the relay needs into your project and checks both agents:

| File it adds | What it is for |
|---|---|
| `scripts/relay.sh` | the relay itself |
| `scripts/go.sh` | starts one agent by hand with the handover prompt already typed |
| `AGENTS.md` | Codex's rules: "follow `CLAUDE.md`", tag commits, plain commands |
| `.codex/config.toml` | Codex model, never stop to ask, stay inside the project sandbox |
| `.codex/rules/paperxlean.rules` | commands Codex may run without asking: git (no push), lake, the anchor checker |
| `.codex/handover.txt` | the prompt `go.sh` gives the agent |
| `source/campaign_TEMPLATE.md` | template for giving the relay a new task (Step 36) |
| two sections at the end of `CLAUDE.md` | "one plain command per call" for unattended runs, and the campaign pointer |

✅ It ends with `Done. Next:` and every line before it is `[ok]` or `[kept]`. If a line shows `[!!]`, it says what to do; fix it and run the script again (it is safe to re-run).

Then save the new files:
```bash
git add AGENTS.md .codex scripts CLAUDE.md .gitignore source/campaign_TEMPLATE.md
git commit -m "Add Codex and relay"
```

### Step 33. Choose the mode

| I want to… | Command (in the project folder) |
|---|---|
| work with Claude Code and watch it | `bash scripts/go.sh claude` |
| work with Codex and watch it | `bash scripts/go.sh codex` |
| leave it running, starting with Claude | `bash scripts/relay.sh` |
| leave it running, starting with Codex | `START_AGENT=codex bash scripts/relay.sh` |

**Only one at a time.** Before starting the relay, close every Claude Code and Codex window that is open in this folder. Before working by hand, stop the relay (Ctrl+C in its window).

### Step 34. Watch the relay (from a second window)

```bash
cd /d/Programming/paperxlean
tail -f source/relay.log
```
✅ You see `relay start: agent=claude, milestones=0`, then `run 1: claude`, and every few minutes the last lines the agent wrote. When an agent hits its limit: `claude hit its usage limit`, then `run N: codex`.

`tail -f` keeps watching forever, **even after the relay has stopped**. Press **Ctrl+C** to get the prompt back; this does not stop the relay. For a one-off look: `tail -n 30 source/relay.log`. Progress as in Step 24 (`git log`, `source/status.md`).

### Step 35. When the relay stops

The last line of `source/relay.log` tells you why:

| Last line | What to do |
|---|---|
| `new milestone written: stopping` | the theorem is finished: go to Step 26 |
| `source/blocker.md exists: stopping for the author` | read `source/blocker.md`, write your answer in `source/decisions.md`, delete `blocker.md`, start the relay again |
| `both agents limited: sleeping 1800s` | nothing; it waits and continues by itself |
| `claude could not start` / `codex could not start` | the lines above it say why (login expired, wrong option). Run `claude` or `codex` by hand once, fix it, start the relay again |
| no new line for hours, relay window still open | an agent may be stuck: Ctrl+C, then start the relay again (it salvages committed work) |

### Step 36. Give the relay its next task

The relay always gives the agent the same short instruction: "read `source/status.md` and continue the campaign". So you set the task **in a file**, not in the command:

1. Copy the template and fill it in:
   ```bash
   cp source/campaign_TEMPLATE.md source/campaign_theorem4.md
   ```
   Write what to do, in order, and which `source/milestone_<name>.md` ends it.
2. Add this line at the very top of `source/status.md`:
   ```
   > **CURRENT CAMPAIGN: see source/campaign_theorem4.md**. This supersedes any "next step" below.
   ```
3. Start the relay (Step 33). It stops when that milestone file appears.

Typical campaigns: the next theorem; or, after you revise the paper, a *rebase*: put the new `.tex` in `source/`, and ask the agent to remap the anchors to the new labels, prove a bridge lemma from the new assumptions to the old ones, and restate the finished theorems as corollaries ([14-interactive-or-relay.md §14.4](14-interactive-or-relay.md#144-giving-the-relay-a-new-task-a-campaign)).

---

## Where to read more

| Topic | Document |
|---|---|
| concepts and roles | [00-overview.md](00-overview.md) |
| setup details and choosing a model | [01-setup.md](01-setup.md) |
| project layout | [02-create-project.md](02-create-project.md) |
| preparing the `.tex` | [03-prepare-source.md](03-prepare-source.md) |
| what `CLAUDE.md` does | [04-standing-rules.md](04-standing-rules.md) |
| statements, audits, hashes | [05-freeze-statements.md](05-freeze-statements.md) |
| the dependency graph | [06-dependency-graph.md](06-dependency-graph.md) |
| running, monitoring, resuming | [07-autonomous-run.md](07-autonomous-run.md) |
| milestones and sealing | [08-milestones-and-sealing.md](08-milestones-and-sealing.md) |
| patches | [09-patches-back-to-paper.md](09-patches-back-to-paper.md) |
| after verification | [10-after-verification.md](10-after-verification.md) |
| problems | [11-troubleshooting.md](11-troubleshooting.md) |
| Codex, manual switching | [13-codex-and-failover.md](13-codex-and-failover.md) |
| interactive vs relay, campaigns, the relay log | [14-interactive-or-relay.md](14-interactive-or-relay.md) |
