#!/usr/bin/env python3
"""build.py [name ...] -- chapters from their templates: src/<name>.xml ->
chapters/<name>.xml, with every @@directive@@ replaced by what the
example files and the recorded outputs hold."""
import re, sys, os, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
S = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EX = os.path.join(S, 'examples')
OUT = os.path.join(S, 'chapters')

def esc(t):
    return t.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')

def sexprs(text):
    out, i, n = [], 0, len(text)
    def skip(i):
        while i < n:
            if text[i].isspace(): i += 1
            elif text[i] == ';':
                while i < n and text[i] != '\n': i += 1
            elif text.startswith('<!--', i):
                i = text.index('-->', i) + 3
            elif text.startswith('<!DOCTYPE', i):
                i = text.index('>', i) + 1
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

def bench(path):
    text = open(os.path.join(EX, path)).read()
    m = re.search(r"\((?:root|element\s+\S+)\s*\(try\b", text)
    rest = text[m.start():]
    a, b = sexprs(rest)[0]
    whole = rest[a:b]
    inner = whole[whole.index('(try') + 4:-2]
    exprs = [inner[a:b] for a, b in sexprs(inner)]
    d, f = os.path.split(path)
    err = open(os.path.join(EX, d, 'expected', f[:-4] + '.err')).read()
    vals = []
    for line in err.splitlines():
        mm = re.match(r'.*?:I: debug "(.*)"$', line)
        if not mm: raise SystemExit(f'{path}: not a debug line: {line}')
        vals.append(mm.group(1))
    if len(vals) != len(exprs): raise SystemExit(f'{path}: {len(exprs)} expressions, {len(vals)} values')
    out = []
    for e, v in zip(exprs, vals):
        lines = e.split('\n')
        lines = [lines[0]] + [l[4:] if l.startswith('    ') else l.lstrip() for l in lines[1:]]
        if len(lines) == 1 and len(lines[0]) + 5 + len(v) <= 72:
            out.append(f'{lines[0]:<30} ==> {v}' if len(lines[0]) <= 30 else f'{lines[0]} ==> {v}')
        else:
            out.extend(lines); out.append(f'  ==> {v}')
    return '\n'.join(out)

def forms(path, prefix):
    text = open(os.path.join(EX, path)).read()
    got = [text[a:b] for a, b in sexprs(text) if text[a:b].startswith(prefix)]
    if not got: raise SystemExit(f'{path}: no form begins {prefix!r}')
    return '\n\n'.join(got)

def directive(m):
    kind, arg = m.group(1), m.group(2).strip()
    if kind == 'sexp': arg = m.group(2).lstrip()
    if kind == 'file':
        return esc(open(os.path.join(EX, arg)).read().rstrip('\n'))
    if kind == 'exp':
        d, f = arg.split('/', 1)
        return esc(open(os.path.join(EX, d, 'expected', f)).read().rstrip('\n'))
    if kind == 'cmd':
        return esc(open(os.path.join(EX, arg + '.cmd')).read().rstrip('\n'))
    if kind == 'bench':
        return esc(bench(arg))
    if kind == 'sexp':
        path, prefix = arg.split(' ', 1)
        return esc(forms(path, prefix))
    if kind == 'sexp1':
        path, prefix = m.group(2).lstrip().split(' ', 1)
        text = open(os.path.join(EX, path)).read()
        got = [text[a:b] for a, b in sexprs(text) if text[a:b].startswith(prefix)]
        if not got: raise SystemExit(f'{path}: no form begins {prefix!r}')
        return esc('\n'.join(got))
    if kind == 'body':
        # a stylesheet without its first line (the document type declaration) and the workbench
        text = open(os.path.join(EX, arg)).read()
        text = text.split('\n', 1)[1].lstrip('\n')
        return esc(text.rstrip('\n'))
    if kind == 'lines':
        path, a, b = arg.split(' ')
        d, f = os.path.split(path)
        ls = open(os.path.join(EX, d, 'expected', f)).read().split('\n')
        return esc('\n'.join(ls[int(a) - 1:int(b)]))
    if kind == 'flines':
        path, a, b = arg.split(' ')
        ls = open(os.path.join(EX, path)).read().split('\n')
        return esc('\n'.join(ls[int(a) - 1:int(b)]))
    if kind == 'defs':
        text = open(os.path.join(EX, arg)).read()
        head = '          (loop (cdr rest))))))\n'
        i = text.index(head) + len(head)
        m = re.search(r"\((?:root|element\s+\S+)\s*\(try\b", text)
        return esc(text[i:m.start()].strip('\n'))
    if kind == 'ref':
        # a table or a number of the appendices of reference: XML as it stands
        import reference
        return reference.ref(arg)
    raise SystemExit('unknown directive ' + kind)

import index

# A listing of a whole file that a message shown in the same chapter names a
# line of has its lines numbered, where it is long enough for that to help
# and short enough for the stylesheet to do it (a row of a table is not
# divided between two pages). @@body leaves out the head of the file: the
# numbers begin where the listing does.
NUMBERED = (9, 45)
def numbered(t):
    shown = ''
    for e in re.findall(r'@@exp ([^@ ]+)@@', t):
        d, f = e.split('/', 1)
        path = os.path.join(EX, d, 'expected', f)
        if os.path.exists(path): shown += d + '\n' + open(path, errors='replace').read() + '\n\f'
    def listing(m):
        attributes, kind, arg = m.group(1), m.group(2), m.group(3)
        if 'linenumbering' in attributes: return m.group(0)
        d, f = arg.split('/', 1)
        text = open(os.path.join(EX, arg)).read()
        first = 1
        if kind == 'body':
            rest = text.split('\n', 1)[1]
            first = 2 + (len(rest) - len(rest.lstrip('\n')))
            text = rest.lstrip('\n')
        count = len(text.rstrip('\n').split('\n'))
        named = any(re.search(r'(^|[\s:/])' + re.escape(os.path.basename(f)) + r':\d+:', part)
                    for part in shown.split('\f') if part.startswith(d + '\n'))
        if not named or not (NUMBERED[0] <= count <= NUMBERED[1]): return m.group(0)
        start = f' startinglinenumber="{first}"' if first != 1 else ''
        return f'<programlisting{attributes} linenumbering="numbered"{start}>@@{kind} {arg}@@</programlisting>'
    return re.sub(r'<programlisting([^>]*)>@@(file|body) ([^@ ]+)@@</programlisting>', listing, t)
# the chapter the terms that only refer to another are laid into
FIRST = 'first-run'
names = sys.argv[1:] or [os.path.basename(p)[:-4] for p in sorted(glob.glob(S + '/src/*.xml'))]
for name in names:
    t = open(f'{S}/src/{name}.xml').read()
    # the listings first, then the index terms of the text (index.py), and
    # the tables of reference last: their rows have their terms already
    t = numbered(t)
    t = re.sub(r'@@(?!ref )(\w+) ([^@]+)@@', directive, t)
    t = index.indexed(name, t, sees_here=(name == FIRST))
    t = re.sub(r'@@(\w+) ([^@]+)@@', directive, t)
    t = index.thinned(t)
    open(f'{OUT}/{name}.xml', 'w').write(t)
    words = len(re.sub(r'<[^>]+>', ' ', t).split())
    print(name, words, 'words')
