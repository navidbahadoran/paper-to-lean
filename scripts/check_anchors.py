r"""Check the frozen-anchor manifest `anchors.toml`.

Hash rule: line references are metadata. Before hashing, every line reference `l.N`, `l.N–M`
or `l.N-M`, together with a following ` [label]`, is replaced by `l.#`. All other bytes are
hashed (SHA-256). So remapping line numbers after a patch does not change a hash, but any
other edit does.

Checks:
1. every [[anchor]] and [[definition]] file matches its `sha256_normalized`;
2. every line reference in the directories listed in [meta].scan carries a label, and that
   label equals the label scripts/texlabels.py assigns to the line in [meta].source;
3. every anchor's `source_lines` start lies in its `source_label`.

Usage (from the repository root, Python >= 3.11 for tomllib):
  python -I scripts/check_anchors.py              check everything
  python -I scripts/check_anchors.py --hash FILE  print the normalized hash of FILE
"""
import hashlib
import pathlib
import re
import sys
import tomllib

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import texlabels  # noqa: E402

REF = re.compile(r"l\.\d+(?:[–-]\d+)?(?: \[[^\]\n]*\])?")
REF_PARTS = re.compile(r"l\.(\d+)(?:[–-](\d+))?(?: \[([^\]\n]*)\])?")


def normalized_hash(path):
    text = pathlib.Path(path).read_text(encoding="utf-8")
    return hashlib.sha256(REF.sub("l.#", text).encode("utf-8")).hexdigest()


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    if len(sys.argv) == 3 and sys.argv[1] == "--hash":
        print(normalized_hash(sys.argv[2]))
        return 0
    root = pathlib.Path.cwd()
    man = tomllib.loads((root / "anchors.toml").read_text(encoding="utf-8"))
    meta = man["meta"]
    _, label = texlabels.label_map(root / meta["source"])
    errors = []
    anchors = man.get("anchor", [])
    defs = man.get("definition", [])
    for e in anchors + defs:
        p = root / e["path"]
        if not p.exists():
            errors.append(f"missing file: {e['path']}")
        elif normalized_hash(p) != e["sha256_normalized"]:
            errors.append(f"hash mismatch: {e['path']}")
    for e in anchors:
        start = int(str(e["source_lines"]).split("-")[0])
        if label(start) != e["source_label"]:
            errors.append(f"{e['export']}: l.{start} is in {label(start)}, not {e['source_label']}")
    files = set()
    for d in meta.get("scan", []):
        files |= set((root / d).rglob("*.lean"))
    nrefs = 0
    for f in sorted(files):
        for m in REF_PARTS.finditer(f.read_text(encoding="utf-8")):
            nrefs += 1
            want = label(int(m.group(1)))
            if m.group(3) != want:
                errors.append(f"{f.relative_to(root)}: {m.group(0)} should carry [{want}]")
    for err in errors:
        print("FAIL", err)
    print(f"checked {len(anchors)} anchors, {len(defs)} definitions, {nrefs} line references: "
          f"{'OK' if not errors else f'{len(errors)} errors'}")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
