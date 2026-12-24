#!/usr/bin/env python3
"""bench.py <file.dsl> [document]  -- run a workbench stylesheet whose root
rule is (root (try EXPR...)) and print 'EXPR ==> VALUE' for every EXPR, the
values taken from what the engine's debug said."""
import re, subprocess, sys, os

def sexprs(text):
    """top-level s-expressions of text, as (start, end) spans"""
    out, i, n = [], 0, len(text)
    def skip(i):
        while i < n:
            if text[i].isspace(): i += 1
            elif text[i] == ';':
                while i < n and text[i] != '\n': i += 1
            else: break
        return i
    def read(i):
        i = skip(i)
        if i >= n: return None
        c = text[i]
        if c in "'`,":
            return read(i + 1)
        if c == '(':
            i += 1
            while True:
                i = skip(i)
                if text[i] == ')': return i + 1
                i = read(i)
        if c == '"':
            i += 1
            while text[i] != '"':
                if text[i] == '\\': i += 1
                i += 1
            return i + 1
        if text.startswith('#\\', i):
            i += 3
            while i < n and not text[i].isspace() and text[i] not in '()': i += 1
            return i
        while i < n and not text[i].isspace() and text[i] not in '()"': i += 1
        return i
    while True:
        i = skip(i)
        if i >= n: break
        j = read(i)
        out.append((i, j))
        i = j
    return out

def main():
    dsl = sys.argv[1]
    doc = sys.argv[2] if len(sys.argv) > 2 else 'empty.xml'
    text = open(dsl).read()
    m = re.search(r"\((?:root|element\s+\S+)\s*\(try\b", text)
    start = m.end()
    # the end of (try ...): balanced
    spans = sexprs(text[m.start():])
    whole = text[m.start():][spans[0][0]:spans[0][1]]
    inner = whole[whole.index('(try') + 4:-2]
    exprs = [inner[a:b] for a, b in sexprs(inner)]
    r = subprocess.run(['dazzle', '-t', 'sgml', '-d', dsl, 'xml.dcl', doc], capture_output=True, text=True, cwd=os.path.dirname(os.path.abspath(dsl)) or '.')
    vals, other = [], []
    for line in r.stderr.splitlines():
        mm = re.match(r'.*?:I: debug "(.*)"$', line)
        if mm: vals.append(mm.group(1))
        else: other.append(line)
    if other or len(vals) != len(exprs):
        print('!!! MISMATCH', len(vals), len(exprs)); print(r.stderr)
    for e, v in zip(exprs, vals):
        lines = e.split('\n')
        # dedent continuation lines by the indentation the expression had in the file
        ind = min([len(l) - len(l.lstrip()) for l in lines[1:] if l.strip()] or [0])
        base = 4
        lines = [lines[0]] + [l[base:] if len(l) - len(l.lstrip()) >= base else l.lstrip() for l in lines[1:]]
        if len(lines) == 1 and len(lines[0]) <= 38:
            print(f'{lines[0]:<38} ==> {v}')
        else:
            print('\n'.join(lines)); print(f'{"":<38} ==> {v}')
    if r.stdout: print('STDOUT:', r.stdout)

main()
