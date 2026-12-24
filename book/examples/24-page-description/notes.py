# notes.py FILE: the footnotes of a page description with origins -- for
# every page the entries of "notes", each with the text of the lines that
# are its own, and the entries of "calls", each with the text of the line
# the footnote is called in
import json
import sys

description = json.load(open(sys.argv[1]))


def text_of(page, line):
    text = ""
    for x, width, op, first, count, element, offset in line[5]:
        text += " " if op < 0 else page["ops"][op][6][first:first + count]
    return text


for number, page in enumerate(description["pages"], 1):
    lines = page["lines"]
    print("page %d, %d lines" % (number, len(lines)))
    for note in page.get("notes", []):
        print("  note", note)
        for line in lines[note[5]:note[6]]:
            print("        " + text_of(page, line))
    for call in page.get("calls", []):
        print("  call", call)
        print("        " + text_of(page, lines[call[1]]))
