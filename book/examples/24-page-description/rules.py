# rules.py FILE: which rule made what on the pages of a page description
# with origins -- every line with its text and the chain of rules that
# led to it, the rule that made it first; then the runs of the line that
# another rule set
import json
import os
import sys

description = json.load(open(sys.argv[1]))


def text_of(page, run):
    x, width, op, first, count = run[:5]
    return " " if op < 0 else page["ops"][op][6][first:first + count]


def said(page, rule):
    """One rule as the page names it."""
    name, line, character, mode, kind = page["rules"][rule][:5]
    what = kind if kind == "none" else "%s:%d %s" % (os.path.basename(name), line + 1, kind)
    if mode:
        what += " of mode " + mode
    if len(page["rules"][rule]) > 5:
        what += ", asked in mode " + page["rules"][rule][5]
    return what


def chain(page, taken):
    """The rules from an entry of "taken" up to the root."""
    out = []
    while taken >= 0:
        rule, taken = page["taken"][taken]
        out.append(said(page, rule))
    return out or ["no rule"]


for number, page in enumerate(description["pages"], 1):
    lines, marks, runs = page["by"]
    for i, line in enumerate(page["lines"]):
        print("page %d, line %d: %s" % (number, i, "".join(text_of(page, r) for r in line[5])))
        for step, rule in enumerate(chain(page, lines[i])):
            print("    %s%s" % ("" if step == 0 else "from ", rule))
        for at, run, taken in runs:
            if at == i:
                print("  run %d: %s" % (run, text_of(page, line[5][run])))
                print("    %s" % chain(page, taken)[0])
