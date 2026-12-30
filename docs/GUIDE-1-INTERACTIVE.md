# Path 1 — Interactive: you work with one agent (Claude Code or Codex)

You start the agent, paste a prompt, and it works while you watch or check in. It can ask you questions. When it hits its usage limit you wait for the reset (or switch agents by hand). To leave two agents running unattended instead, use [GUIDE-2-RELAY.md](GUIDE-2-RELAY.md).

Follow the steps in order. Each step says **what to do**, the **exact command**, and **what you should see** (✅). Do not skip the checks.

- Commands are for a terminal: **Git Bash** on Windows, **Terminal** on macOS or Linux. Where they differ, both are given.
- Replace `paperx` with a short name for your paper: lowercase letters and digits only (for example `growthpaper`). The Lean project is then `paperxlean`.
- *As of December 2026.* If a command fails, check the linked official page; install commands change over time.

> **First time?** Run the whole guide once on the one-page toy paper in [`examples/toy-paper`](../examples/toy-paper/README.md) (about two hours of agent time). It checks your setup and shows every stage before you spend days on your own paper.

---

## Part A — Set up your computer (once, about 1–2 hours)

> **Windows notes.**
> - Run every command in **Git Bash**, not PowerShell or cmd.
> - If an agent opens but typing does nothing, start it with `winpty` (`winpty claude`, `winpty codex`). For a permanent alias, point `winpty` at Codex's own `codex.exe` from npm (not `codex.cmd`, which breaks quoted prompts): `alias codex='winpty "$(ls "$(cygpath -u "$(npm prefix -g)")"/node_modules/@openai/codex/node_modules/@openai/codex-win32-*/vendor/*/bin/codex.exe | head -1)"'`. A plain `alias codex='winpty codex'` can start an older copy bundled with the Codex desktop app. After `setup_relay.sh` (GUIDE-2, Step 17), `bash scripts/go.sh codex` does this for you.
> - Install each agent **one way only**. After installing or updating, `type -a claude codex` must list the copy you installed first.
> - Keep projects near the drive root (for example `D:\Programming`), so paths stay short.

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

### Step 4. Install Node.js (needed to install the agents)

Download the **LTS** version from <https://nodejs.org> and install it with the default options.

**Close the terminal and open a new one** (a terminal opened before the install does not see Node). Check:
```bash
node --version
```
✅ `v20` or higher. Windows, if "command not found" in a new Git Bash: `echo 'export PATH="/c/Program Files/nodejs:$HOME/AppData/Roaming/npm:$PATH"' >> ~/.bashrc`, then open a new terminal.

### Step 5. Install Lean (through elan)

Keep Lean inside ROOT. Add these lines **to the end of your `~/.bashrc`** (Windows Git Bash) or `~/.zshrc` (macOS), one set for your system, then run `source ~/.bashrc` (or `source ~/.zshrc`):
```bash
export ELAN_HOME=D:/Programming/.elan                                  # Windows: D:/ form, not /d/ (adjust the drive)
export PATH="/d/Programming/.elan/bin:$PATH"                           # Windows: same folder, /d/ form
export ELAN_HOME=$HOME/programming/.elan; export PATH="$ELAN_HOME/bin:$PATH"   # macOS/Linux
```
On Windows, `ELAN_HOME` must be in the `D:/...` form: Lean and the agents are Windows programs and read `/d/Programming` as `D:\d\Programming`.

Install:
```bash
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh -s -- -y --default-toolchain none
```
**Close the terminal and open a new one.** Check:
```bash
elan --version
```
✅ `elan 4.x` or similar, and `echo $ELAN_HOME` prints the folder you chose. If "command not found": check the lines in `~/.bashrc`, or see <https://lean-lang.org/install/>.

**Also install uv** (it runs the warm Lean checker, lean-lsp-mcp, that the agents use to check files in seconds). Install it system-wide, not inside a Python virtual environment (run `deactivate` first if your prompt shows one):
```bash
powershell -NoProfile -ExecutionPolicy ByPass -Command "irm https://astral.sh/uv/install.ps1 | iex"   # Windows
curl -LsSf https://astral.sh/uv/install.sh | sh                                                  # macOS/Linux
```
Open a new terminal. ✅ `which uvx` prints a path (Windows: `/c/Users/<you>/.local/bin/uvx`). If not: `echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc` and open a new terminal.

### Step 6. Install your agent and log in

Pick **one**. You can add the other later.

**Option 1: Claude Code** (needs a paid Claude plan; Max recommended for long runs).

```bash
npm install -g @anthropic-ai/claude-code
claude --version
```
✅ A version number. If npm warns that install scripts were not run, repeat with `npm install -g @anthropic-ai/claude-code --allow-scripts=@anthropic-ai/claude-code`. If this fails, use the installer on <https://docs.claude.com/en/docs/claude-code/setup>. Use one install method only; `claude update` updates it later.

**Log in.** You need a paid Claude plan with high usage; **Max** is recommended for long runs (<https://claude.ai>, Settings → Billing). Run `claude` (Windows: if typing does nothing, close it with Ctrl+C and run `winpty claude`), follow the login link in your browser, then type `/exit`.
✅ Next time you run `claude`, it opens without asking you to log in.

**Option 2: OpenAI Codex.**

You need a ChatGPT or OpenAI plan that includes Codex.
```bash
npm install -g @openai/codex
codex --version
```
✅ A version number. If this fails, see <https://developers.openai.com/codex/cli>.

**Log in.** Run `codex`, follow the login link in your browser, then type `/exit`.
✅ Next time you run `codex`, it opens without asking you to log in.

(Gemini, through Google's Antigravity CLI, can join later as a third agent in the relay: [GUIDE-2](GUIDE-2-RELAY.md#optional-add-gemini-as-a-third-agent).)

### Step 7. Clone the toolkit and the skills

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

### Step 8. Create the Lean project

```bash
cd /d/Programming            # Windows; macOS/Linux: cd ~/programming
lake new paperxlean math
cd paperxlean
ls
```
✅ You see `lakefile.toml`, `lean-toolchain` and a few other files.

### Step 9. Choose and pin the Mathlib version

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
4. Choose a **library prefix**: a capitalised name for your Lean libraries, for example `GrowthPaper` (toy run: `Toy`). Then fill in the template:
   ```bash
   P=GrowthPaper        # ← your prefix
   sed -i "s/paperxlean/$(basename "$PWD")/; s/PaperX/$P/g; s/<mathlib tag, e.g. v4.xx.0>/$TAG/" lakefile.toml
   grep -n 'name\|rev' lakefile.toml
   ```
   ✅ It shows your project name, `rev = "` followed by your TAG, and the four libraries `…Prob`, `…Model`, your prefix, `…Anchor`. (macOS: use `sed -i ''` instead of `sed -i`.)

### Step 10. Download Mathlib

```bash
lake update
lake exe cache get
```
✅ The first command downloads Mathlib's source (a few minutes); the second downloads the compiled files (a few minutes). If `lake exe cache get` says files are missing, run it again. If a later build says `Batteries.olean ... does not exist`, run `lake build Batteries` and then `lake build Mathlib` (both reuse the cache).

### Step 11. Create the four libraries

Use the same prefix as in the step before (if you opened a new terminal, set it again):
```bash
P=GrowthPaper                 # ← your prefix
for L in ${P}Prob ${P}Model ${P} ${P}Anchor; do mkdir -p $L; printf -- '-- root module; imports are added as modules are written\n' > $L.lean; done
rm -rf Paperxlean Paperxlean.lean Main.lean .github   # sample library and GitHub workflows that lake new created (named after your project, first letter capital)
lake build ${P}Prob ${P}Model ${P}
printf 'import Mathlib\n' > MathlibCheck.lean && lake env lean MathlibCheck.lean && rm MathlibCheck.lean
```
✅ The build ends with `Build completed successfully` in seconds, and the last line prints nothing within about a minute (Mathlib loads from the downloaded cache). If either starts compiling thousands of Mathlib files, stop it (Ctrl+C) and redo the "Download Mathlib" step.

The root files stay without `import Mathlib` on purpose: with it, every build of every library loads all of Mathlib, which is slow and uses several GB of memory per process.

### Step 12. Copy the helper files from the toolkit

```bash
mkdir -p source scripts
cp ../paper-to-lean/scripts/*.py scripts/
cp ../paper-to-lean/templates/source/*.md source/
cp ../paper-to-lean/templates/anchors.toml .
cp ../paper-to-lean/templates/CLAUDE.md .
cp ../paper-to-lean/templates/mcp.json .mcp.json
mkdir -p .claude && cp ../paper-to-lean/templates/claude/settings.json .claude/settings.json
ls source scripts
```
(`.mcp.json` and `.claude/settings.json` give Claude Code the warm Lean checker, lean-lsp-mcp, that runs through uv from Step 5: one Lean server keeps Mathlib loaded, so a check takes seconds instead of 20–40 s. Codex gets the same from its `config.toml` in Step 16.)

✅ `source/` has `patch_log.md decisions.md status.md milestone_TEMPLATE.md` and the ready-made `campaign_*.md` files (used by the relay); `scripts/` has `check_anchors.py texlabels.py patch_hunks.py`.

### Step 13. Install the skills into the project

For **Claude Code**:
```bash
python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project . --dry-run
python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project .
ls .claude/skills
```
(macOS/Linux: `python3` instead of `python`.)

For **Codex**:
```bash
python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent codex --project . --dry-run
python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent codex --project .
ls .agents/skills
```
(macOS/Linux: `python3` instead of `python`.)

✅ About 12 folders: `lean-workflow`, `lean-orchestrator`, `lean-statement-audit`, `build-proof-dependency-graph`, …

Windows: the skills are installed as links; if the install reports a link or permission error, turn on **Developer Mode** (Settings → System → For developers) and run it again.

### Step 14. Put your paper in

1. Make sure your paper is **one `.tex` file** containing everything, appendices included. If it uses `\input{…}`, combine it first (for example `latexpand main.tex > paperx.tex`).
2. Make sure every theorem, lemma, assumption and definition has a `\label{…}`.
3. Copy it in twice:
   ```bash
   cp /path/to/your/paperx.tex source/paperx_frozen.tex
   cp source/paperx_frozen.tex source/paperx_work.tex
   ```
   (Windows example: `cp /c/Users/you/Downloads/paperx.tex source/paperx_frozen.tex`. From Overleaf: Menu → Download → Source, unzip, use the main `.tex`.)
   Toy run: `cp ../paper-to-lean/examples/toy-paper/toy.tex source/toy_frozen.tex` (and use `toy` for `paperx` throughout).

✅ `ls source` shows `paperx_frozen.tex` and `paperx_work.tex`.

### Step 15. Write the standing rules (`CLAUDE.md`)

**What it is.** `CLAUDE.md` is a plain-text file in the project folder. Claude Code reads it automatically at the start of **every** session (Codex reads `AGENTS.md`, which says "follow `CLAUDE.md`"), including after a crash or a restart. It holds the rules that let the agent run for hours without asking you anything:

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

You do not write it from scratch: the template you copied in "Copy the helper files" already contains all of this. You only fill in the parts specific to your paper.

**Option 1: let the agent fill it in (recommended).** Start your agent in the project (`claude`, or `winpty claude` on Windows; or `codex`), then paste:

```
Read source/paperx_work.tex. Then fill in every <...> placeholder in CLAUDE.md and anchors.toml for this paper: project name, paper name, library prefix <your prefix>, the .tex file stem, the main theorems in order with their \label, the assumptions, and the kinds of general mathematics the proofs need (from the cited external results). Delete the template comment block. Show me the filled-in Goal paragraph, theorem list and assumption list, and change nothing else in the files.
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

More detail: [standing-rules.md](reference/standing-rules.md).

### Step 16. Only if you use Codex: give it its rules and settings

Skip this step if you use Claude Code.

```bash
cp ../paper-to-lean/templates/AGENTS.md .
mkdir -p .codex/rules
cp ../paper-to-lean/templates/codex/config.toml .codex/config.toml
cp ../paper-to-lean/templates/codex/rules/project.rules .codex/rules/paperxlean.rules
```

| File | What it does |
|---|---|
| `AGENTS.md` | Codex's rules: follow `CLAUDE.md`, tag commits `(agent: codex)`, one plain command per call |
| `.codex/config.toml` | the model and effort; never stop to ask; stay inside the project sandbox |
| `.codex/rules/paperxlean.rules` | commands Codex may run without asking: git (no push), lake, the anchor checker |

Then run `codex` once in the project and answer **Yes** when it asks whether to trust this folder (it reads `.codex/` only in trusted folders). Type `/exit`.
✅ Next time `codex` starts here, its header shows the model from `config.toml`.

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

### Step 18. Start your agent in the project

```bash
cd /d/Programming/paperxlean       # macOS/Linux: cd ~/programming/paperxlean
```

**Claude Code:**
```bash
claude                             # Windows, if typing does nothing: winpty claude
```
Inside it, type `/model opus`. ✅ It confirms the model.

Then allow the commands it needs, once per project: type `/permissions`, choose **Allow** → **Add rule**, and add these rules one by one:
```
Bash(lake:*)
Bash(git:*)
Bash(python:*)
mcp__lean-lsp
```
(macOS/Linux: also `Bash(python3:*)`.) Save to **Project settings (local)**, press Esc. ✅ It can now build, commit and run the checker without asking; everything else still asks.

**Codex:**
```bash
codex
```
✅ The header shows the model from `.codex/config.toml`. No permission step: `.codex/rules/` already allows git, lake and the checker, and Codex never stops to ask.

**Check the warm Lean checker.** In Claude Code type `/mcp`: ✅ `lean-lsp` is listed as connected (Codex: `/mcp` lists it too). If it is missing, check `which uvx` in a terminal (Step 5) and restart the agent.

**Use one agent at a time in a folder.** Never have Claude Code and Codex open in the same project at once.

### Step 19. Freeze the Lean statements of your main theorems

Paste into your agent:

```
Read CLAUDE.md and follow it. Phase 1: use lean-project-architecture to plan the modules of the four libraries, and write the model, the definitions and the assumptions of the paper in the Model library. Phase 2: write one anchor file per main theorem in the Anchor library (the exact statement, with `sorry` as the proof). Audit each one with a fresh lean-statement-audit subagent (Codex: a fresh pass with no memory of writing it), record it in anchors.toml with its hash, and run scripts/check_anchors.py. Stop after Phase 2 and show me each main theorem's Lean statement next to the LaTeX statement.
```

✅ After 1–3 hours it shows you each theorem in Lean next to your LaTeX. **Read them.** This is the one place where your judgement matters most: a proof of the wrong statement is worthless. If one is wrong, say what is wrong; the agent makes a corrected version and re-audits it.

### Step 20. Build the dependency graph

The dependency graph lists every result, definition, assumption, proof step and outside result the paper uses, and which uses which. The agent follows it from your theorems down to Mathlib. You do not draw it yourself: **the agent builds it with the `build-proof-dependency-graph` skill**, which you installed in Part B. That skill comes with a checker script, `proof_depgraph.py`.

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

More detail, with an example graph: [dependency-graph.md](reference/dependency-graph.md).

### Step 21. Start checking the proofs

Paste:

```
Continue per CLAUDE.md: prove the first theorem in the list, bottom-up through its closure in the dependency graph, with parallel workers, until its milestone. Do not stop before the milestone except as CLAUDE.md allows.
```

✅ The agent plans, starts workers ("Agent: …"), builds, commits. It writes your proof of the first theorem in Lean, step by step, and Lean checks each step. From here on it runs by itself until the theorem is finished.

### Step 22. Leave it running

- Leave the terminal window open. Do not type into the agent while it is working (Claude Code shows `Waiting for … background agents`).
- Your computer must stay on and awake. On Windows: Settings → System → Power → Sleep: Never, while it runs.

### Step 23. Check progress (from a second terminal)

Open a **second** Git Bash or Terminal window:
```bash
cd /d/Programming/paperxlean
git log --format='%h %ad %s' --date=format:%H:%M -10    # what got finished, and when
sed -n 1,30p source/status.md                           # where it is now
ls source | grep milestone                              # finished theorems
```
✅ New commits appear every 5–30 minutes while it works.

### Step 24. If it stops: what to type

| You see | Claude Code | Codex |
|---|---|---|
| a usage-limit message with a reset time | wait until then; paste **PROMPTS.md, prompt 4** | wait until then; paste **PROMPTS.md, prompt 4** |
| it stopped, no new `milestone_*.md` file | type `continue per CLAUDE.md` | type `continue per AGENTS.md` |
| you closed the window or restarted | `claude --continue` (Windows: `winpty claude --continue`), then **PROMPTS.md, prompt 3** | `codex resume --last` (or a fresh `codex`), then **PROMPTS.md, prompt 11** |
| a permission question | Yes for a normal build or check command, No for anything unexpected | (does not ask; refused commands are noted in `source/status.md`) |

**Do not want to wait for a reset?** Switch agents: exit the one that is limited, start the other in the same folder and paste the handover prompt (**PROMPTS.md, prompt 11**). Everything it needs is on disk (commits and `source/status.md`). This needs Part B set up for both agents (skills for both, and the Codex step). After you run `bash ../paper-to-lean/scripts/setup_relay.sh` once ([GUIDE-2, Step 17](GUIDE-2-RELAY.md#step-17-add-codex-and-the-relay-one-command)) the shortcut is `bash scripts/go.sh codex` (or `claude`, or `gemini` with Google AI Pro/Ultra and the Antigravity CLI). If you do this often, use the relay instead: [GUIDE-2-RELAY.md](GUIDE-2-RELAY.md).

### Step 25. When a theorem is finished (milestone)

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
4. Send the agent on: paste **PROMPTS.md, prompt 5** with your decisions.

---

## Part D — Bring the fixes into your real paper (15 minutes per milestone)

### Step 26. Get the exact changes

1. Download the current version of your manuscript as `MANUSCRIPT.tex` into the project folder (Overleaf: Menu → Download → Source).
2. Run:
   ```bash
   python scripts/patch_hunks.py source/paperx_frozen.tex source/paperx_work.tex MANUSCRIPT.tex
   ```
✅ It prints, for example, `12 hunks: {'APPLY': 10, 'DONE': 2, 'MISSING': 0}` and writes `source/patch_hunks.md`.

### Step 27. Apply them

Open `source/patch_hunks.md`. For each **APPLY** item:
- **Overleaf:** turn on Review → Track changes; press Ctrl+F; paste the FIND text; replace it with the REPLACE text.
- **Local LaTeX:** or let the script do all of them:
  ```bash
  python scripts/patch_hunks.py source/paperx_frozen.tex source/paperx_work.tex MANUSCRIPT.tex --apply MANUSCRIPT_patched.tex
  ```

Recompile. ✅ No errors.

THEOREM and MAJOR patches: discuss with your co-authors first ([patches-to-paper.md](reference/patches-to-paper.md#what-to-apply-and-what-to-discuss-first)).

### Step 28. Next theorem

Paste **PROMPTS.md, prompt 5** with your decisions from the milestone. The agent starts the next theorem in the list. Repeat Parts C (from "Leave it running") and D for each theorem. After the last one, see [after-verification.md](reference/after-verification.md).

**If you revise the paper** (new assumptions, restated theorems): paste **PROMPTS.md, prompt 7** (rebase) at a milestone.

---

Prompts: [prompts/PROMPTS.md](../prompts/PROMPTS.md). Background: [reference/](reference/README.md). Problems: [troubleshooting.md](reference/troubleshooting.md).
