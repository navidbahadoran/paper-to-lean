# 2. Create the Lean project for paper X

> **As of December 2026** (Lean 4 / Mathlib conventions of that date). If a command fails, check <https://lean-lang.org> and the Mathlib README.

Below, the paper is called **X**, the project folder `paperxlean`, and the library prefix `PaperX`. Pick short names without hyphens: Lean module names cannot contain them.

## 2.1 Create the project

```bash
cd $ROOT
lake new paperxlean math        # creates a project that depends on Mathlib
cd paperxlean
```

## 2.2 Pin Lean and Mathlib

Pick a Mathlib release tag (prefer a recent one; list them with `git ls-remote --tags https://github.com/leanprover-community/mathlib4 | tail -20`). The project's `lean-toolchain` must match the Lean version that tag uses.

1. Replace `lakefile.toml` with [`templates/lakefile.toml`](../templates/lakefile.toml), and fill in:
   - `name`, the four library names;
   - `rev = "<mathlib tag>"`;
   - `packagesDir = "../lean-common/packages"` if you share Mathlib (step 1.3); otherwise delete that line.
2. Set the toolchain to Mathlib's:
   ```bash
   curl -sL https://raw.githubusercontent.com/leanprover-community/mathlib4/<mathlib tag>/lean-toolchain > lean-toolchain
   cat lean-toolchain
   ```
3. Fetch the dependencies and the compiled Mathlib cache:
   ```bash
   lake update          # only now, once; it writes lake-manifest.json
   lake exe cache get   # downloads compiled Mathlib; takes minutes, not hours
   ```
4. Create the four library roots, so the build has something to build:
   ```bash
   for L in PaperXProb PaperXModel PaperX PaperXAnchor; do
     mkdir -p $L
     printf -- '-- root module; imports are added as modules are written\n' > $L.lean
   done
   lake build PaperXProb PaperXModel PaperX
   printf 'import Mathlib\n' > MathlibCheck.lean && lake env lean MathlibCheck.lean && rm MathlibCheck.lean
   ```
   The build takes seconds; the Mathlib check about a minute. If either starts compiling Mathlib from scratch, the cache did not match: rerun `lake exe cache get`. Keep `import Mathlib` out of the root files: with it every build loads all of Mathlib.

## 2.3 Folders and helper files

```bash
mkdir -p source scripts
cp /path/to/paper-to-lean/scripts/check_anchors.py scripts/
cp /path/to/paper-to-lean/scripts/texlabels.py     scripts/
cp /path/to/paper-to-lean/templates/anchors.toml   .
cp /path/to/paper-to-lean/templates/CLAUDE.md      .
cp /path/to/paper-to-lean/templates/source/*.md    source/
```

The resulting layout:

```
paperxlean/
├── CLAUDE.md              standing rules for the agent (step 4)
├── anchors.toml           manifest of frozen statements (step 5)
├── lakefile.toml          libraries and the Mathlib pin
├── lean-toolchain
├── PaperXProb/  PaperXProb.lean      general mathematics layer
├── PaperXModel/ PaperXModel.lean     model, definitions, assumptions
├── PaperX/      PaperX.lean          lemmas and theorems
├── PaperXAnchor/ PaperXAnchor.lean   frozen statements (quarantined)
├── scripts/
│   ├── check_anchors.py   hashes and label-checked line references
│   └── texlabels.py       maps a line of the .tex to its \label
├── source/
│   ├── paperx_frozen.tex  never edited (step 3)
│   ├── paperx_work.tex    the agent's copy (step 3)
│   ├── patch_log.md       every patch to the working copy
│   ├── decisions.md       every proof-route decision
│   ├── status.md          live progress
│   └── milestone_<thm>.md one per finished theorem
└── .claude/skills/        links to the installed skills
```

## 2.4 Install the skills into the project

```bash
python $ROOT/LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project . --dry-run
python $ROOT/LeanAutoformalizationSkills/scripts/install_skills.py --agent claude --project .
ls .claude/skills
```

## 2.5 Git

```bash
cat >> .gitignore <<'EOF'
.lake/
__pycache__/
.claude/settings.local.json
EOF
git init
git add -A
git commit -m "Lean project for paper X: Mathlib pin, layers, helper scripts"
```

The agent commits after every green build, so the history doubles as a progress log and lets you roll back.

**Optional:** create a **private** GitHub repository and push. You make it public at the end ([10-after-verification.md](10-after-verification.md)).

## Checklist

- [ ] `lake build PaperXProb PaperXModel PaperX` is green
- [ ] `.claude/skills/` lists the skills
- [ ] `source/`, `scripts/`, `anchors.toml`, `CLAUDE.md` exist
- [ ] first commit made
