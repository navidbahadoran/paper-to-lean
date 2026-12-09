r"""Turn the agent's patches into FIND/REPLACE pairs for your real manuscript.

The agent patches source/<paperx>_work.tex. This script diffs it against
source/<paperx>_frozen.tex and, for each changed region, builds a FIND string that occurs
exactly once in your manuscript (TARGET), together with its REPLACE text.

For each hunk it reports one of:
  APPLY    FIND occurs once in TARGET: ready to apply
  DONE     REPLACE already occurs in TARGET: applied earlier
  MISSING  FIND not found: you edited that passage since the freeze; apply by hand

Usage (from the project root):
  python -I scripts/patch_hunks.py source/paperx_frozen.tex source/paperx_work.tex MANUSCRIPT.tex
      → writes source/patch_hunks.md (readable) and source/patch_hunks.json
  add --apply OUT.tex to also write a patched copy of MANUSCRIPT.tex with every APPLY hunk applied

TARGET can be the frozen file itself (for a dry run) or a copy of your manuscript
(for Overleaf: Menu → Download → Source, or the Overleaf–Git integration).
"""
import difflib
import json
import pathlib
import sys


def hunks(frozen, work, target, min_len=40):
    a, b = frozen.split("\n"), work.split("\n")
    sm = difflib.SequenceMatcher(None, a, b, autojunk=False)
    out = []
    for tag, i1, i2, j1, j2 in sm.get_opcodes():
        if tag == "equal":
            continue
        k = 0
        while True:
            pre = a[max(0, i1 - k):i1]
            post = a[i2:i2 + (1 if k else 0)]
            find = "\n".join(pre + a[i1:i2] + post)
            repl = "\n".join(pre + b[j1:j2] + post)
            ok_src = find and frozen.count(find) == 1 and len(find) >= min_len
            if ok_src or k > 50:
                break
            k += 1
        if repl in target and find not in target:
            status = "DONE"
        elif target.count(find) == 1:
            status = "APPLY"
        else:
            status = "MISSING"
        out.append({"line": i1 + 1, "status": status, "find": find, "replace": repl})
    return out


def main(argv):
    if len(argv) not in (4, 6):
        print(__doc__)
        return 2
    frozen, work, target = (pathlib.Path(p).read_text(encoding="utf-8") for p in argv[1:4])
    H = hunks(frozen, work, target)
    root = pathlib.Path("source")
    root.mkdir(exist_ok=True)
    (root / "patch_hunks.json").write_text(json.dumps(H, ensure_ascii=False, indent=1), encoding="utf-8")
    md = ["# Patch hunks (frozen → work), checked against " + argv[3], ""]
    for n, h in enumerate(H, 1):
        md += [f"## {n}. line {h['line']} — {h['status']}", "", "**FIND**", "```latex", h["find"], "```",
               "**REPLACE**", "```latex", h["replace"], "```", ""]
    (root / "patch_hunks.md").write_text("\n".join(md), encoding="utf-8")
    counts = {s: sum(h["status"] == s for h in H) for s in ("APPLY", "DONE", "MISSING")}
    print(f"{len(H)} hunks: {counts}; wrote source/patch_hunks.md and .json")
    if len(argv) == 6 and argv[4] == "--apply":
        t = target
        for h in H:
            if h["status"] == "APPLY" and t.count(h["find"]) == 1:
                t = t.replace(h["find"], h["replace"])
        pathlib.Path(argv[5]).write_text(t, encoding="utf-8")
        print("wrote", argv[5])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
