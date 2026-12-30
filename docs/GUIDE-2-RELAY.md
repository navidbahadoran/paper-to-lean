# Path 2 — Unattended: Claude Code, Codex (and optionally Gemini) in relay

A script runs the agents one after the other, in non-interactive mode. When one hits its usage limit the next continues from the commits. It stops by itself at each milestone, and you read the report. Nobody types prompts: each stage of the work is a short *campaign* file. To work with one agent and watch it instead, use [GUIDE-1-INTERACTIVE.md](GUIDE-1-INTERACTIVE.md).

You need **both** a Claude plan (Max recommended) and a ChatGPT/OpenAI plan with Codex. A Google AI Pro or Ultra plan adds Gemini as an optional third agent ([below](#optional-add-gemini-as-a-third-agent)).

Follow the steps in order. Each step says **what to do**, the **exact command**, and **what you should see** (✅). Do not skip the checks.

- Commands are for a terminal: **Git Bash** on Windows, **Terminal** on macOS or Linux. Where they differ, both are given.
- Replace `paperx` with a short name for your paper: lowercase letters and digits only (for example `growthpaper`). The Lean project is then `paperxlean`.
- *As of December 2026.* If a command fails, check the linked official page; install commands change over time.

> **First time?** Run the whole guide once on the one-page toy paper in [`examples/toy-paper`](../examples/toy-paper/README.md) (about two hours of agent time). It checks your setup and shows every stage before you spend days on your own paper.

---

## Part A — Set up your computer (once, about 1–2 hours)

> **Windows notes.**
> - Run every command in **Git Bash**, not PowerShell or cmd.
> - If an agent opens but typing does nothing, start it with `winpty` (`winpty claude`, `winpty codex`). For a permanent alias, point `winpty` at Codex's own `codex.exe` from npm (not `codex.cmd`, which breaks quoted prompts): `alias codex='winpty "$(ls "$(cygpath -u "$(npm prefix -g)")"/node_modules/@openai/codex/node_modules/@openai/codex-win32-*/vendor/*/bin/codex.exe | head -1)"'`. A plain `alias codex='winpty codex'` can start an older copy bundled with the Codex desktop app. After Step 17, `bash scripts/go.sh codex` does this for you.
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

### Step 6. Install Claude Code and log in

```bash
npm install -g @anthropic-ai/claude-code
claude --version
```
✅ A version number. If npm warns that install scripts were not run, repeat with `npm install -g @anthropic-ai/claude-code --allow-scripts=@anthropic-ai/claude-code`. If this fails, use the installer on <https://docs.claude.com/en/docs/claude-code/setup>. Use one install method only; `claude update` updates it later.

**Log in.** You need a paid Claude plan with high usage; **Max** is recommended for long runs (<https://claude.ai>, Settings → Billing). Run `claude` (Windows: if typing does nothing, close it with Ctrl+C and run `winpty claude`), follow the login link in your browser, then type `/exit`.
✅ Next time you run `claude`, it opens without asking you to log in.

### Step 7. Install Codex and log in

You need a ChatGPT or OpenAI plan that includes Codex.
```bash
npm install -g @openai/codex
codex --version
```
✅ A version number. If this fails, see <https://developers.openai.com/codex/cli>.

**Log in.** Run `codex`, follow the login link in your browser, then type `/exit`.
✅ Next time you run `codex`, it opens without asking you to log in.

**Optional: Gemini as a third agent** (Google AI Pro or Ultra). Install the Antigravity CLI and log in as in [Optional: add Gemini as a third agent](#optional-add-gemini-as-a-third-agent); you can also add it any time later.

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
4. Choose a **library prefix**: a capitalised name for your Lean libraries, for example `GrowthPaper` (toy run: `Toy`). Then fill in the template:
   ```bash
   P=GrowthPaper        # ← your prefix
   sed -i "s/paperxlean/$(basename "$PWD")/; s/PaperX/$P/g; s/<mathlib tag, e.g. v4.xx.0>/$TAG/" lakefile.toml
   grep -n 'name\|rev' lakefile.toml
   ```
   ✅ It shows your project name, `rev = "` followed by your TAG, and the four libraries `…Prob`, `…Model`, your prefix, `…Anchor`. (macOS: use `sed -i ''` instead of `sed -i`.)

### Step 11. Download Mathlib

```bash
lake update
lake exe cache get
```
✅ The first command downloads Mathlib's source (a few minutes); the second downloads the compiled files (a few minutes). If `lake exe cache get` says files are missing, run it again. If a later build says `Batteries.olean ... does not exist`, run `lake build Batteries` and then `lake build Mathlib` (both reuse the cache).

### Step 12. Create the four libraries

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

### Step 13. Copy the helper files from the toolkit

```bash
mkdir -p source scripts
cp ../paper-to-lean/scripts/*.py scripts/
cp ../paper-to-lean/templates/source/*.md source/
cp ../paper-to-lean/templates/anchors.toml .
cp ../paper-to-lean/templates/CLAUDE.md .
ls source scripts
```
✅ `source/` has `patch_log.md decisions.md status.md milestone_TEMPLATE.md` and the ready-made `campaign_*.md` files (used by the relay); `scripts/` has `check_anchors.py texlabels.py patch_hunks.py`.

### Step 14. Install the skills for both agents

```bash
python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project .
python ../LeanAutoformalizationSkills/scripts/install_skills.py --agent codex --project .
ls .claude/skills .agents/skills
```
(macOS/Linux: `python3` instead of `python`. Add `--dry-run` first to see what it will do. Windows: the skills are installed as links; if it reports a link or permission error, turn on **Developer Mode** (Settings → System → For developers) and run it again.)

✅ Both folders list about 12 skills: `lean-workflow`, `lean-orchestrator`, `lean-statement-audit`, `build-proof-dependency-graph`, …

### Step 15. Put your paper in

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

### Step 16. Write the standing rules (`CLAUDE.md`)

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

### Step 17. Add Codex and the relay (one command)

Run Codex once in the project and answer **Yes** when it asks whether to trust this folder (it reads its project settings only in trusted folders), then `/exit`:
```bash
codex
```
Then run the setup script:
```bash
bash ../paper-to-lean/scripts/setup_relay.sh
```

| File it adds | What it is for |
|---|---|
| `scripts/relay.sh` | the relay |
| `scripts/go.sh` | starts one agent by hand, with the handover prompt already typed |
| `AGENTS.md` | Codex's rules: follow `CLAUDE.md`, tag commits, one plain command per call |
| `.codex/config.toml` | Codex model; never stop to ask; stay inside the project sandbox |
| `.codex/rules/paperxlean.rules` | commands Codex may run without asking: git (no push), lake, the anchor checker |
| `.codex/handover.txt` | the prompt `go.sh` gives the agent |
| two sections at the end of `CLAUDE.md` | "one plain command per call" for unattended runs; how to find the current campaign |

✅ It ends with `Done. Next:` and every line before it is `[ok]` or `[kept]`. A `[!!]` line says what to fix; fix it and run the script again (safe to re-run).

**Claude's command permissions.** In relay mode Claude Code runs with an allow list written in `scripts/relay.sh` (`CLAUDE_CMD`): file tools, `lake`, `git`, `python` and read-only shell commands. Nothing else runs, and nothing asks. To allow another command, add `"Bash(<command>:*)"` to that list.

### Step 18. Save everything in Git

```bash
printf '.lake/\n__pycache__/\n.claude/settings.local.json\n' >> .gitignore
git init
git add -A
git commit -m "Project for paper X: Mathlib pin, layers, helper files, source"
```
✅ The commit succeeds. (Optional: create a **private** repository on GitHub and push.)

**Part B is done.**

---

## Part C — Run the relay (hours to days; you only read the reports)

**How it works.** `scripts/relay.sh` starts one agent in non-interactive mode with a short fixed instruction: *read `source/status.md`, keep what builds, continue the current campaign*. When the agent ends its turn, the relay starts it again. When it hits its usage limit, the relay starts the next agent in the rotation (Claude Code → Codex → Gemini, if installed), which picks up from the commits. When all are limited, it sleeps 30 minutes. It stops by itself when a new `source/milestone_*.md` appears, when the agent writes `source/blocker.md` (it needs you), or if an agent cannot start.

**The task is a file, not a command.** Each stage of the work is a *campaign*: a file `source/campaign_<name>.md` that says what to do and which milestone ends it. `bash scripts/campaign.sh <name>` makes it the current one. Ready-made campaigns are already in `source/`: `statements`, `depgraph`, `theorem` (a template you copy per theorem) and `rebase`.

**One agent at a time.** While the relay runs, do not open Claude Code, Codex or Gemini in this folder. To step in by hand, stop the relay first (Ctrl+C in its window).

**Choose the models.** Each agent runs the model you set when you start the relay; without a setting it uses its default. Recommended (December 2026; list what your account offers with `codex --help` and `agy models`):

| Agent | Setting | Recommended |
|---|---|---|
| Claude Code | `CLAUDE_MODEL` (default `opus`) | `claude-opus-5-6` (needs Claude Code 2.1.354 or newer: `claude update`) |
| Codex | `CODEX_MODEL`, or `model` and `model_reasoning_effort` in `.codex/config.toml` | `gpt-6.2-sol`, effort `high` |
| Gemini | `GEMINI_MODEL` (default: chosen by Antigravity) | the strongest Gemini in `agy models`, at high effort (for example `gemini-4-carbon-high`) |

```bash
CLAUDE_MODEL=claude-opus-5-6 CODEX_MODEL=gpt-6.2-sol GEMINI_MODEL=gemini-4-carbon-high bash scripts/relay.sh
```
The first line of `source/relay.log` shows the models in use.

**Step in by hand (interactive) on the same project.** Stop the relay, then start one agent with the handover prompt already typed. The same model settings apply:
```bash
bash scripts/go.sh claude          # or: codex, gemini
```
When you exit, `bash scripts/relay.sh` continues from the commits.

**Warm Lean checks.** With uv installed (Step 5), `setup_relay.sh` then adds `.mcp.json` and `.claude/settings.json` (Claude), an `[mcp_servers.lean-lsp]` entry (Codex) and `.agents/mcp_config.json` (Gemini), so the agents check files through lean-lsp-mcp: one Lean server keeps Mathlib loaded, and a check takes seconds instead of the 20–40 s of a cold `lake env lean`. The first check of a session still takes about 40 s. Test:
```bash
claude -p "Use the lean-lsp tools to show the diagnostics of MathlibCheck.lean. Reply with the result only." --allowedTools "mcp__lean-lsp"
```
(Create `MathlibCheck.lean` first with `printf 'import Mathlib\n' > MathlibCheck.lean`, and delete it afterwards.) ✅ "no diagnostics".

**Limits, sessions and audits.** When every agent has hit its limit, the relay reads the reset time from the limit messages and sleeps until the earliest one (30 minutes if none is given). After its first run, Codex resumes its own session instead of starting fresh; turn this off with `CODEX_RESUME=0 bash scripts/relay.sh`, and run no other Codex session on the computer while the relay runs. Claude has statements it wrote audited by Codex (`scripts/audit.sh`, read-only), so author and auditor are different models.

### Step 19. Freeze the statements of your main theorems

```bash
cd /d/Programming/paperxlean       # macOS/Linux: cd ~/programming/paperxlean
bash scripts/campaign.sh statements
bash scripts/relay.sh
```
✅ The relay prints `relay start: rotation=claude codex gemini, first=claude, milestones=…` and `run 1: claude`. After 1–3 hours it prints `new milestone written: stopping`. To start with Codex instead: `START_AGENT=codex bash scripts/relay.sh`. To change the order or leave an agent out: `AGENTS="codex claude" bash scripts/relay.sh`.

Windows: leave the Git Bash window open; your computer must stay awake (Settings → System → Power → Sleep: Never).

### Step 20. Watch it (from a second terminal)

```bash
cd /d/Programming/paperxlean
tail -f source/relay.log          # live; Ctrl+C to stop watching (the relay keeps running)
git log --format='%h %ad %s' --date=format:%H:%M -10    # what got committed, and when
sed -n 1,30p source/status.md                           # where it is now
```
✅ New log lines every few minutes; new commits every 5–30 minutes. When an agent hits its limit you see `claude hit its usage limit`, then `run N: codex`.

`tail -f` keeps watching **even after the relay has stopped**: it does not return to the prompt by itself. Press **Ctrl+C**. For a one-off look: `tail -n 30 source/relay.log`.

### Step 21. When the relay stops

The last line of `source/relay.log` says why:

| Last line | What to do |
|---|---|
| `new milestone written: stopping` | read the milestone file (next steps) |
| `source/blocker.md exists: stopping for the author` | read `source/blocker.md`, write your answer in `source/decisions.md`, delete `blocker.md`, run `bash scripts/relay.sh` again |
| `all agents limited: sleeping 1800s` | nothing: it waits and continues by itself |
| `claude could not start` / `codex could not start` / `gemini could not start` | the lines above it say why (login expired, unknown option). Run `claude`, `codex` or `agy` by hand once, fix it, start the relay again |
| `gemini: some commands were refused by its permission policy` | Gemini's sandbox skipped a command (often `lake`). See *Optional: add Gemini* below |
| no new line for hours, window still open | Ctrl+C, then start the relay again: the next agent keeps what was committed |
| `codex --version` shows an older version than you installed | another `codex` comes first on your PATH (often the one bundled with the Codex desktop app, which updates only with the app). Run `type -a codex`. Put the npm folder first: `echo 'export PATH="$(cygpath -u "$(npm prefix -g)"):$PATH"' >> ~/.bashrc` and open a new terminal. If you use `alias codex='winpty codex'`, winpty searches the Windows PATH and still finds the app's copy: change the alias to the one in the *Windows notes* at the top (it points at npm's `codex.exe`). The relay itself is not affected by aliases |

### Step 22. Review the statements

Open `source/milestone_statements.md`. It shows each main theorem in LaTeX and in Lean, side by side. **Read them.** This is the one place where your judgement matters most: a proof of the wrong statement is worthless.

- All correct: go on.
- One is wrong: write what is wrong in `source/decisions.md`, then run the campaign again (`bash scripts/relay.sh`; delete `source/milestone_statements.md` first so it does not stop at once), or fix it with the agent by hand: `bash scripts/go.sh claude`, explain, `/exit`.

### Step 23. Build the dependency graph

```bash
bash scripts/campaign.sh depgraph
bash scripts/relay.sh
```
✅ After 1–3 hours: `new milestone written: stopping`. Open `source/milestone_depgraph.md` and spend 15 minutes on it:
- **External results.** Each is either in Mathlib (cheap) or must be proved from scratch (expensive). A very deep one may deserve a decision now.
- **`SOURCE_GAP` nodes.** Steps your paper uses but never proves. These are where corrections will come from.
- **Excluded items.** Results no main theorem uses are never checked. Add them as extra theorems if you want them checked.

Background, with an example graph: [dependency-graph.md](reference/dependency-graph.md).

### Step 24. Check a theorem's proof

```bash
cp source/campaign_theorem.md source/campaign_thm1.md
```
Open `source/campaign_thm1.md` and replace `<Theorem N>` and `<thm:label>` (for example `Theorem 1` and `thm:consistency`) and `<thm>` (for example `thm1`). Then:
```bash
bash scripts/campaign.sh thm1
bash scripts/relay.sh
```
✅ `campaign.sh` refuses if a `<…>` placeholder is left. The relay runs for hours to days and stops with `new milestone written: stopping`.

### Step 25. When a theorem is finished (milestone)

The relay stops when `source/milestone_<thm>.md` appears. Then:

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
4. Write your decisions (accept or reject each THEOREM and MAJOR patch) into the next theorem's campaign file (Part D, last step).

---

### Optional: add Gemini as a third agent

If you have Google AI Pro or Ultra, the relay can use Gemini as a third agent. On 18 June 2026 Google replaced Gemini CLI with the **Antigravity CLI** (`agy`) for these plans, so the relay uses `agy`.

1. Install it from https://antigravity.google/docs/install?tab=cli (Windows needs version 1.4.4 or newer for the sandbox), then run `agy login`.
2. In your project folder run `agy` once, trust the folder, and exit.
3. Run `bash ../paper-to-lean/scripts/setup_relay.sh` again: it now checks `agy` and asks it for a one-word answer.

That is all: `relay.sh` adds Gemini to the rotation whenever `agy` is on your PATH, and tells it to follow `AGENTS.md`, like Codex.

Gemini runs as `agy --mode=auto -p <prompt>`: it may edit files in the project and runs commands inside its terminal sandbox. If the log shows `gemini: some commands were refused`, allow them once in `~/.gemini/antigravity-cli/settings.json` (the file may not exist yet; create it):

```bash
mkdir -p ~/.gemini/antigravity-cli
cat > ~/.gemini/antigravity-cli/settings.json <<'EOF'
{ "permissions": { "allow": ["command(lake)", "command(git)", "command(python)", "command(python3)"] } }
EOF
```
If that file already exists, add the four entries to its `allow` list instead of overwriting it.

The Antigravity quota on Google AI Pro is small, so expect Gemini to cover the gaps while the other two are limited rather than to do most of the work.

---

### Start over on a final version of the paper

When the paper has changed so much that you want a fresh verification, keep the same project folder and clean it; do not create a new project.

```bash
git tag pre-fresh-$(date +%F)                         # the old work stays in git history
git rm -r -q PaperXProb PaperXModel PaperX PaperXAnchor
for L in PaperXProb PaperXModel PaperX PaperXAnchor; do printf -- '-- root module\n' > $L.lean; done
cp /path/to/final.tex source/paperx_frozen.tex && cp source/paperx_frozen.tex source/paperx_work.tex
cp ../paper-to-lean/templates/anchors.toml .           # fill in its [meta] block again
cp ../paper-to-lean/templates/source/{status,patch_log,decisions}.md source/
git rm -q source/milestone_[!T]*.md                    # old milestone reports (keeps milestone_TEMPLATE.md)
```

Then in `CLAUDE.md` update the theorem list and add one line: *earlier work is in git history (tag `pre-fresh-…`); do not read, check out or copy it*. Commit, and start with `bash scripts/campaign.sh statements`. The root files stay empty on purpose: `import Mathlib` in them makes every build load all of Mathlib.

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

```bash
cp source/campaign_theorem.md source/campaign_thm2.md     # fill in the theorem and your decisions from the milestone
bash scripts/campaign.sh thm2
bash scripts/relay.sh
```
Repeat Parts C (from "Check a theorem's proof") and D for each theorem. After the last one, see [after-verification.md](reference/after-verification.md).

**If you revise the paper** (new assumptions, restated theorems): put the new `.tex` in `source/` as `paperx_frozen_v2.tex`, fill in `source/campaign_rebase.md` (what changed), then `bash scripts/campaign.sh rebase` and `bash scripts/relay.sh`. The agent remaps the statements to your new labels, proves a bridge lemma from the new assumptions to the old ones, and restates the finished theorems as corollaries, without re-proving them.

---

Problems: [troubleshooting.md](reference/troubleshooting.md).
