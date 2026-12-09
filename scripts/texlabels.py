r"""Map each line of a LaTeX source to the \label of the source unit it belongs to.

Rule (recorded in anchors.toml [meta].label_rule):
1. the innermost labelled environment containing the line (theorem-like or display);
2. otherwise, inside a `proof`, the closer of: the label of the last theorem-like
   environment ending before the proof, and the last sectioning label before the proof;
3. otherwise, the most recent \label that is not inside any environment
   (section, subsection, paragraph or appendix labels).

Usage: python -I scripts/texlabels.py source/paperx_work.tex LINE [LINE ...]
"""
import re
import sys

THM = {"lemma", "theorem", "proposition", "corollary", "definition", "assumption",
       "remark", "condition", "example"}
LABELABLE = THM | {"equation", "equation*", "align", "align*", "gather", "multline",
             "figure", "table", "subequations", "eqnarray"}
SECTION = re.compile(r"\\(part|chapter|section|subsection|subsubsection|paragraph)\*?[\[{]")
TOKEN = re.compile(r"\\(begin|end)\{([a-zA-Z*]+)\}|\\label\{([^}]+)\}")


def spans(lines):
    """Return environment spans [name, start, end, label] and outside-env labels."""
    stack, out, free = [], [], []
    for n, line in enumerate(lines, 1):
        for m in TOKEN.finditer(line):
            if m.group(1) == "begin":
                stack.append([m.group(2), n, None, None])
            elif m.group(1) == "end":
                for k in range(len(stack) - 1, -1, -1):
                    if stack[k][0] == m.group(2):
                        sp = stack.pop(k)
                        sp[2] = n
                        out.append(sp)
                        break
            else:
                lab = m.group(3)
                host = [s for s in stack if s[0] in LABELABLE]
                if host and host[-1][3] is None:
                    host[-1][3] = lab
                elif not host and (SECTION.search(line)
                                   or (n > 1 and SECTION.search(lines[n - 2]))):
                    free.append((n, lab))
    return out, free


def label_map(path):
    """Return the source lines and a function from a line number to its label."""
    lines = open(path, encoding="utf-8").read().split("\n")
    out, free = spans(lines)
    labelled = [s for s in out if s[3] and s[0] in LABELABLE]
    thms = sorted((s for s in labelled if s[0].rstrip("*") in THM), key=lambda s: s[1])
    proofs = [s for s in out if s[0] == "proof"]

    def label(n):
        inner = [s for s in labelled if s[1] <= n <= s[2]]
        if inner:
            return max(inner, key=lambda s: s[1])[3]
        for p in proofs:
            if p[1] <= n <= p[2]:
                cands = [(t[1], t[3]) for t in thms if t[2] <= p[1]]
                cands += [(k, lab) for (k, lab) in free if k <= p[1]]
                if cands:
                    return max(cands)[1]
        prev = [lab for (k, lab) in free if k <= n]
        return prev[-1] if prev else None

    return lines, label


if __name__ == "__main__":
    _, label = label_map(sys.argv[1])
    for a in sys.argv[2:]:
        print(a, label(int(a)))
