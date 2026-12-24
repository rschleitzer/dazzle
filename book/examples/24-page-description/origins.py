# origins.py FILE at X Y            the character at a point of page 1
# origins.py FILE of ELEMENT OFFSET the place of a character
# Lengths in points. FILE is a page description with origins.
import json
import sys

description = json.load(open(sys.argv[1]))


def edges(page, run):
    """The left edges of the characters of a run, and its right edge."""
    x, width, op, first, count = run[:5]
    if op < 0:
        return [x, x + width]
    text = page["ops"][op]
    size, advances = text[4], text[7]
    units = description["fonts"][text[3]]["units"]
    spacing = text[8] if len(text) > 8 else 0
    at = text[1] + sum(advances[:first]) * size / units + first * spacing
    found = []
    for i in range(first, first + count):
        found.append(at)
        at += advances[i] * size / units + spacing
    return found + [at]


def at(x, y):
    page = description["pages"][0]
    for line in page["lines"]:
        top, height = line[1], line[3]
        if not top <= y < top + height:
            continue
        for run in line[5]:
            if run[5] < 0 or not run[0] <= x < run[0] + run[1]:
                continue
            xs = edges(page, run)
            index = max(i for i in range(len(xs) - 1) if xs[i] <= x)
            return "element %d, offset %d" % (run[5], run[6] + index)
    return "no character of the document"


def of(element, offset):
    for number, page in enumerate(description["pages"], 1):
        for line in page["lines"]:
            if len(line) > 7 and line[7] == 1:
                continue
            for run in line[5]:
                if run[5] != element or not 0 <= offset - run[6] < run[4]:
                    continue
                xs = edges(page, run)
                x = xs[min(offset - run[6], len(xs) - 2)]
                return "page %d, x %.3f, baseline %.3f" % (
                    number, x / 1000, line[4] / 1000)
    return "not on a page"


if sys.argv[2] == "at":
    print(at(float(sys.argv[3]) * 1000, float(sys.argv[4]) * 1000))
else:
    print(of(int(sys.argv[3]), int(sys.argv[4])))
