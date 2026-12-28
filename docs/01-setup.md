# 1. One-time setup

> **As of December 2026.** Install commands, versions, model names and plan limits change over time. If a command fails, follow the linked official page.

Everything here is done once per computer. The commands are for **Windows with Git Bash** and for **macOS/Linux** (bash or zsh). Where they differ, both are given.

> **Pick one root folder** for all your Lean work and keep everything in it, for example `D:\Programming` on Windows or `~/programming` on macOS/Linux. Below it is written `$ROOT`.

---

## 1.1 Base tools

| Tool | Why | Install |
|---|---|---|
| **Git** | version control; the agent commits after every green build | Windows: <https://git-scm.com/download/win> (this also installs **Git Bash**; use it as your terminal). macOS: `xcode-select --install`. Linux: your package manager |
| **Python ≥ 3.11** | helper scripts (anchor checker, skill installer) | <https://www.python.org/downloads/>. On Windows tick "Add python.exe to PATH" |
| **Node.js ≥ 18** | needed for the npm install of Claude Code | <https://nodejs.org> (LTS) |
| **VS Code** + the `lean4` extension (optional) | to read Lean files with goals and errors shown | <https://code.visualstudio.com>, then Extensions → "lean4" |

Check:
```bash
git --version
python --version      # or python3 --version
node --version
```

## 1.2 Lean (elan, the Lean version manager)

Lean is installed through **elan**, which downloads the exact Lean version each project pins.

**Optional, to keep everything under `$ROOT`:** set `ELAN_HOME` before installing.
```bash
# Windows Git Bash (persist it: add the line to ~/.bashrc)
export ELAN_HOME=/d/Programming/.elan
# macOS/Linux
export ELAN_HOME=$HOME/programming/.elan
```

**Install:**
```bash
# macOS / Linux / Git Bash
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh -s -- -y --default-toolchain none
```
On Windows you can use PowerShell instead:
```powershell
curl -O --location https://raw.githubusercontent.com/leanprover/elan/master/elan-init.ps1
powershell -ExecutionPolicy Bypass -f elan-init.ps1
```
Restart the terminal, then check:
```bash
elan --version
```
Official instructions, if anything changes: <https://lean-lang.org/install/>.

## 1.3 A shared Mathlib (optional, but saves gigabytes)

Every Lean project normally downloads its own Mathlib (about 5 GB with the compiled cache). If you will verify several papers, share one copy:

```bash
mkdir -p $ROOT/lean-common
```
Each project's `lakefile.toml` then sets `packagesDir = "../lean-common/packages"` (see [02-create-project.md](02-create-project.md)). **All projects sharing it must pin the same Mathlib version.** Never run `lake update` in one project without updating the others.

## 1.4 Claude Code

Claude Code is Anthropic's agentic coding tool. It runs in your terminal, reads and edits files in the project folder, runs commands, and can spawn subagents.

**Install** (see <https://docs.claude.com/en/docs/claude-code/setup> for the current options, including a native installer):
```bash
npm install -g @anthropic-ai/claude-code
claude --version
```

**Log in:** run `claude` in any folder and follow the browser login. A paid plan is required. See "Pick a model and plan" below.

**Windows note:** in Git Bash, if `claude` does not respond to keyboard input, start it as `winpty claude`.

## 1.5 The formalization skills

Clone Scott Armstrong's skills somewhere permanent, for example next to your projects:

```bash
cd $ROOT
git clone https://github.com/scottnarmstrong/LeanAutoformalizationSkills.git
cd LeanAutoformalizationSkills
python scripts/install_skills.py --help
```

You install them **per project** later (step 2), with
```bash
python $ROOT/LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project $ROOT/paperxlean --dry-run
python $ROOT/LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project $ROOT/paperxlean
```
This creates links in `paperxlean/.claude/skills/`. **Keep the clone where it is**: the links point into it. If links are not allowed on your system (some Windows setups), ask Claude Code to copy the complete skill folders instead, as the skills' README explains.

The skills you will use most:

| Skill | Used for |
|---|---|
| `lean-workflow` | the overall procedure for formalizing a statement |
| `build-proof-dependency-graph` | extracting the paper's dependency graph |
| `lean-project-architecture` | designing libraries, modules and declarations |
| `lean-statement-audit` | independent check that a Lean statement matches the source |
| `lean-orchestrator` | splitting work into worker tasks, integrating, sealing |
| `lean-search-discovery` | finding existing Mathlib results before writing new ones |
| `lean-proof-patterns`, `lean-elaboration`, `lean-naming-style`, `lean-learnings` | writing and debugging proofs |
| `lean-public-release` | preparing the repository for publication |

## 1.6 Pick a model and plan

Choosing the model is the decision that matters most for cost and success.

### The roles need different strength

| Role | Recommended | Why |
|---|---|---|
| **Orchestrator** (the main session) | **Claude Opus** (for example Opus 5.6, `claude-opus-5-6`) | reads the paper, designs statements, judges whether a proof step is wrong and how to patch it. This needs the strongest everyday reasoning |
| **Workers** (subagents) | **Opus** for hard mathematical nodes (concentration inequalities, delicate limits); **Sonnet** for routine Lean writing, refactors and builds | Sonnet is cheaper and fast for mechanical work |
| **Auditors** | **Opus** | they must catch subtle mismatches in quantifiers and hypotheses |

**Top-tier models** (for example Claude Fable) are stronger but use much more of your allowance. Opus is usually sufficient for a full research paper. Use a top-tier model only if Opus repeatedly fails on a specific node, and only for that node.

**Set the model** inside Claude Code:
```
/model opus
```
The orchestrator choice is also written into `CLAUDE.md`, so workers follow it (see [04-standing-rules.md](04-standing-rules.md)).

### Plan and usage limits

Long autonomous runs need a plan with a high usage allowance, such as a **Max** plan. Usage is metered in rolling windows (for example a 5-hour window). When a window runs out, running workers fail with an error like:
```
You've hit your 5-hour limit · resets 1:50pm
```
Nothing is lost: files stay on disk and commits are kept. Resume after the reset time ([07-autonomous-run.md](07-autonomous-run.md#usage-limits)). To make an allowance last longer, cap parallel workers at 2.

Check current plans and limits at <https://support.claude.com>.

## 1.7 Permissions (so the agent can run unattended)

By default Claude Code asks before running commands. For an unattended run, allow the few commands the workflow needs **for this project only**. In Claude Code:

```
/permissions
```
Add **allow** rules, saved in **Project settings (local)**:
```
Bash(lake:*)
Bash(git:*)
Bash(python:*)
```
(add `Bash(python3:*)` on macOS/Linux). Keep everything else on "ask". Do not grant blanket permissions, and do not let the agent edit its own permission settings.

## Checklist

- [ ] `git`, `python`, `node`, `elan`, `claude` all print versions
- [ ] logged in to Claude Code; `/model opus` works
- [ ] `LeanAutoformalizationSkills` cloned under `$ROOT`
- [ ] (optional) `$ROOT/lean-common` created
