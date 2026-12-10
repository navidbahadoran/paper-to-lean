# 9. Carrying patches back to your manuscript

The agent only edits its working copy. Your real manuscript changes only when you carry patches over, normally once per milestone.

## 9.1 Get exact FIND/REPLACE pairs

The patch log describes each patch, but some entries describe the change in words rather than as exact LaTeX. The reliable source is the **diff between the frozen and working copies**:

```bash
# download your current manuscript as MANUSCRIPT.tex (Overleaf: Menu → Download → Source)
python -I scripts/patch_hunks.py source/paperx_frozen.tex source/paperx_work.tex MANUSCRIPT.tex
```
It writes `source/patch_hunks.md` with, for each changed region:
- **APPLY**: the FIND string occurs exactly once in your manuscript; ready to paste.
- **DONE**: already applied in an earlier batch.
- **MISSING**: you edited that passage since the freeze; apply it by hand, using the patch log's reason.

Match each hunk to its patch id with the line numbers in `source/patch_log.md`.

## 9.2 Apply them

**Overleaf, with track changes** (recommended when co-authors review):
1. Turn on Review → Track changes.
2. For each APPLY hunk: Ctrl+F the FIND text, replace it with REPLACE.
3. Recompile; check there are 0 errors.

**Local LaTeX / Git:**
```bash
python -I scripts/patch_hunks.py source/paperx_frozen.tex source/paperx_work.tex MANUSCRIPT.tex --apply MANUSCRIPT_patched.tex
diff MANUSCRIPT.tex MANUSCRIPT_patched.tex | less
```

**Or let an assistant do it.** Give Claude the hunk file and your manuscript and ask it to apply the APPLY hunks with track changes. In Overleaf this needs browser access. Ask it to verify that each FIND occurs exactly once before replacing, and to recompile.

## 9.3 What to apply, and what to discuss first

| Severity | Default |
|---|---|
| MINOR | apply in batches; mention them to co-authors as "proof corrections" |
| MAJOR | read the reason; apply after you understand it; tell co-authors explicitly |
| THEOREM | discuss with co-authors before applying. Put it in as a **separate, clearly marked proposal** (for example a primed copy, "Assumption 3′", next to the original), so it can be accepted or rejected as one unit |

## 9.4 Keep the two copies aligned

After a batch, the working copy and your manuscript should differ only by:
- patches you decided not to apply (note them in `source/decisions.md`);
- your own proposals waiting for co-authors (statement upgrades, restructured assumptions);
- cosmetic fixes you made while applying.

A quick check: rerun `patch_hunks.py`. Everything should be DONE or deliberately skipped.

Do not send your manuscript back into the agent's `source/` folder mid-campaign. If your manuscript has changed in substance, do the **rebase** at the next milestone (PROMPTS.md, prompt 7).
