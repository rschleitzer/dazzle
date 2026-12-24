# lines.py FILE: every line of a page description with origins -- its
# page, its baseline in points, and its text, with what the document
# does not have in brackets
import json
import sys

description = json.load(open(sys.argv[1]))
for number, page in enumerate(description["pages"], 1):
    for line in page["lines"]:
        text = ""
        for x, width, op, first, count, element, offset in line[5]:
            if op < 0:
                piece = " "
            else:
                piece = page["ops"][op][6][first:first + count]
            text += piece if element >= 0 else "[" + piece + "]"
        again = "  (set again)" if line[7:8] == [1] else ""
        print("%d %8.3f  %s%s" % (number, line[4] / 1000, text, again))
