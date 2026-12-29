#!/usr/bin/env python3
"""build.py [--check] [name ...] -- chapters from their templates:
src/<name>.xml -> chapters/<name>.xml, with every @@directive@@ replaced by
what the example files and the recorded outputs hold. The chapters are
those of the three books of the set, dazzle-book.xml; a chapter of the set
in another language is <language>/<name>, src/de/first-run.xml ->
chapters/de/first-run.xml, and takes from the same examples. What is
English in a chapter and is written by a script -- the index terms, the
tables of the reference -- comes for such a chapter from files that lie
with its templates, src/<language>/index.txt, lines.txt and words.txt
(index.py, reference.py); a chapter that needs a text they have not is not
made, and the script says which.

  @@file <dir>/<file>@@            a file of the examples, whole
  @@body <dir>/<file>@@            a stylesheet without its first line
  @@flines <dir>/<file> <a> <b>@@  lines a to b of a file
  @@sexp <dir>/<file> <begin>@@    the forms of a stylesheet that begin so,
                                   a blank line between them (@@sexp1: none)
  @@cmd <dir>/<name>@@             the command line of <name>.cmd
  @@exp <dir>/<file>@@             what a command gave (examples/<dir>/expected/<file>)
  @@lines <dir>/<file> <a> <b>@@   lines a to b of that
  @@bench <dir>/<stylesheet>@@     the expressions of a workbench, each
                                   with the value the engine reported
  @@defs <dir>/<stylesheet>@@      the definitions a workbench has before
                                   its expressions
  @@ref <table>@@                  a table of the two appendices of
                                   reference (reference.py)

On its way a chapter gets its index terms (index.py, from src/index.txt:
none is written in a template of Installation or of the User's Guide) and
the numbers of the lines of a listing that a message shown in the same
chapter names a line of. A chapter without a template -- most of the
Developer's Guide -- is written by hand and left alone.

--check writes nothing and says which chapters are not what their templates
give (exit 1 if any). Asked of all chapters, --check then runs the checks
beside this script, which need no engine either: index.py (the index of
each book against what an index is to be), reference.py (every name of the
language has its line), names.py (what the Developer's Guide marks up as a
name of the sources is one) and languages.py (a set in another language is
the English one chapter by chapter). The first two are asked of every
language that has a set. What they say is shown, and a failure of theirs
is one of this."""
import re, sys, os, glob, subprocess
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
        return reference.ref(arg)
    raise SystemExit('unknown directive ' + kind)

import index, reference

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
args = sys.argv[1:]
check = '--check' in args
given = [a for a in args if a != '--check']
# (the templates of the English chapters, then those of each other language)
names = given or ([os.path.basename(p)[:-4] for p in sorted(glob.glob(S + '/src/*.xml'))]
                  + [os.path.relpath(p, S + '/src')[:-4].replace(os.sep, '/') for p in sorted(glob.glob(S + '/src/*/*.xml'))])
other = 0
def made(name):
    """The chapter a template gives."""
    language, _, chapter = name.rpartition('/')
    index.use(language)
    # the chapter of each book the terms that only refer to another are
    # laid into: the first of the book that has a template
    templates = {os.path.basename(p)[:-4] for p in glob.glob(os.path.join(S, 'src', language, '*.xml'))}
    sees = {first: book for book, first in index.first_chapters(templates).items() if first}
    with open(f'{S}/src/{name}.xml', encoding='utf-8') as f:
        t = f.read()
    # the listings and the tables of reference first (their rows have
    # their index terms already), then the index terms of the text
    # (index.py)
    t = numbered(t)
    t = re.sub(r'@@(\w+) ([^@]+)@@', directive, t)
    t = index.indexed(chapter, t, sees_here=sees.get(chapter))
    lacks = reference.lacking()
    if lacks: raise SystemExit('\n'.join(lacks))
    return t

for name in names:
    try:
        t = made(name)
    except SystemExit as e:
        # (one chapter that cannot be made does not hide the next)
        print(name, 'IS NOT MADE:')
        print('  ' + str(e).replace('\n', '\n  '))
        other += 1
        continue
    if check:
        try:
            with open(f'{OUT}/{name}.xml', encoding='utf-8') as f:
                same = f.read() == t
        except OSError:
            same = False
        print(name, 'as its template gives it' if same else 'IS NOT what its template gives')
        other += not same
        continue
    os.makedirs(os.path.dirname(f'{OUT}/{name}.xml'), exist_ok=True)
    with open(f'{OUT}/{name}.xml', 'w', encoding='utf-8') as f:
        f.write(t)
    words = len(re.sub(r'<[^>]+>', ' ', t).split())
    print(name, words, 'words')
if check and not given:
    for script in ('index.py', 'reference.py', 'names.py', 'languages.py'):
        held = subprocess.run([sys.executable, '-I', os.path.join(S, 'tools', script)], capture_output=True, text=True)
        print((held.stdout + held.stderr).rstrip('\n'))
        other += held.returncode != 0
if other:
    raise SystemExit(1)
