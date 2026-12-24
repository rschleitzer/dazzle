#!/usr/bin/env python3
"""reference.py -- the tables of the two appendices of reference, made from
what the engine says of the language.

The names, their arguments, the classes with their characteristics and the
initial values are read from examples/37-reference/expected/knowledge.out,
which is what `dssslls --knowledge` printed when the examples were recorded
(the language server asks the engine's interpreter; run.sh says when it
prints something else). The line on a name is the book's, from
src/lines.txt, or the language server's, from expected/lines.out.

build.py calls ref(what) for a directive @@ref what@@; run by itself this
file says which names have no line and which lines have no name.
"""
import json, os, re, sys

S = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXPECTED = os.path.join(S, 'examples', '37-reference', 'expected')

def esc(t):
    return t.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')

_loaded = None
def load():
    global _loaded
    if _loaded: return _loaded
    knowledge = json.load(open(os.path.join(EXPECTED, 'knowledge.out')))
    said, called, symbols = {}, {}, {}
    for line in open(os.path.join(EXPECTED, 'lines.out')):
        kind, name, values, text, what = line.rstrip('\n').split('\t')
        said[kind, name], called[kind, name], symbols[kind, name] = text, what, values.split()
    own, kind = {}, None
    for line in open(os.path.join(S, 'src', 'lines.txt')):
        line = line.rstrip('\n')
        if not line or line.startswith('#'): continue
        m = re.fullmatch(r'\[(\w+)\]', line)
        if m: kind = m.group(1); continue
        name, text = line.split('\t')
        if (kind, name) not in said:
            raise SystemExit(f'src/lines.txt: the engine has no {kind} {name}')
        own[kind, name] = text
    _loaded = (knowledge, said, called, symbols, own)
    return _loaded

def line_of(kind, name):
    knowledge, said, called, symbols, own = load()
    return own.get((kind, name)) or said.get((kind, name), '')

def lit(name):
    return f'<literal>{esc(name)}</literal>'

def table(widths, head, rows):
    out = ['<informaltable>', f'  <tgroup cols="{len(widths)}">']
    for i, w in enumerate(widths):
        out.append(f'    <colspec colname="c{i + 1}" colwidth="{w}*"/>')
    out.append('    <thead>\n      <row>')
    out += [f'        <entry>{h}</entry>' for h in head]
    out.append('      </row>\n    </thead>\n    <tbody>')
    for row in rows:
        out.append('      <row>')
        out += [f'        <entry>{cell}</entry>' for cell in row]
        out.append('      </row>')
    out.append('    </tbody>\n  </tgroup>\n</informaltable>')
    return '\n'.join(out)

def arguments(p):
    """What a procedure takes, in a few characters."""
    low, more, rest = p['required'], p['optional'], p['rest']
    if rest: return 'any' if low == 0 else f'{low} or more'
    if more: return f'{low} to {low + more}'
    return str(low)

# ---- the kinds of names ------------------------------------------------

def names(): return load()[0]['names']

def forms(): return [n for n in names() if 'form' in n]

def value_procedure(n):
    return 'value of the characteristic' in load()[2].get(('procedure', n['name']), '')

def composed(n): return re.fullmatch(r'c[ad]{2,4}r', n['name']) is not None

def internal(n): return n['name'].startswith('__')

def procedures():
    """The procedures that have a row of their own."""
    return [n for n in names() if 'procedure' in n
            and not value_procedure(n) and not composed(n) and not internal(n)]

def classes(): return [n for n in names() if 'class' in n]

def inherited(): return [n for n in names() if 'inherited' in n]

def own_characteristics():
    """name -> the classes that say it is theirs, for what is not inherited."""
    where = {}
    for c in classes():
        for name in c['class']['characteristics']:
            where.setdefault(name, []).append(c['name'])
    inh = {n['name'] for n in inherited()}
    return {name: cs for name, cs in where.items() if name not in inh}

def external():
    return [e for e in load()[0]['external-procedures']]

def prolog_values():
    """What the prolog defines as a value that is a procedure -- (define name
    (maker ...)) -- and the engine's answer therefore does not name: read from
    the prolog itself, as the engine lays it out (examples/31-specifications)."""
    prolog = open(os.path.join(S, 'examples', '31-specifications', 'expected', 'engine', 'builtins.dsl')).read()
    known = {n['name'] for n in names()}
    found = re.findall(r'^\(define\s+([^\s()]+)\s+\(', prolog, re.M)
    return [name for name in found if name not in known]

# ---- what build.py asks for ---------------------------------------------

def count(what):
    if what == 'forms': return len(forms())
    if what == 'forms2': return len([n for n in forms() if n.get('option2')])
    if what == 'procedures': return len(procedures())
    if what == 'all-procedures': return len([n for n in names() if 'procedure' in n])
    if what == 'prolog': return len([n for n in names() if n.get('procedure', {}).get('prolog')])
    if what == 'prolog-listed': return len([n for n in procedures() if n['procedure'].get('prolog')])
    if what == 'value-procedures': return len([n for n in names() if 'procedure' in n and value_procedure(n)])
    if what == 'composed': return len([n for n in names() if 'procedure' in n and composed(n)])
    if what == 'internal': return len([n for n in names() if 'procedure' in n and internal(n)])
    if what == 'classes': return len(classes())
    if what == 'atomic': return len([n for n in classes() if n['class'].get('atomic')])
    if what == 'inherited': return len(inherited())
    if what == 'ignored': return len([n for n in inherited() if n['inherited'].get('ignored')])
    if what == 'own': return len(own_characteristics())
    if what == 'symbols': return len(load()[0]['symbols'])
    if what == 'characters': return len(load()[0]['characters'])
    if what == 'prolog-values': return len(prolog_values())
    if what == 'prolog-all': return count('prolog') + len(prolog_values())
    if what == 'external': return len(external())
    if what == 'external-standard': return len([e for e in external() if e.startswith('ISO/IEC 10179')])
    if what == 'external-other': return len([e for e in external() if not e.startswith('ISO/IEC 10179')])
    raise SystemExit(f'reference: nothing to count as {what}')

def forms_table():
    rows = []
    for n in sorted(forms(), key=lambda n: n['name']):
        rows.append([lit(n['name']), 'with <option>-2</option>' if n.get('option2') else '',
                     esc(line_of('form', n['name']))])
    return table([3, 2, 9], ['Form', 'Read', 'What it is'], rows)

def procedures_tables():
    """Several tables, by the first character, so that none is longer than a few pages."""
    spans = ['ac', 'dh', 'im', 'nn', 'or', 'sz']
    groups = {}
    for n in sorted(procedures(), key=lambda n: n['name']):
        first = n['name'][0]
        key = next((s for s in spans if s[0] <= first <= s[1]), '*') if first.isalpha() else '*'
        groups.setdefault(key, []).append(n)
    out = []
    for key in sorted(groups):
        rows = []
        for n in groups[key]:
            p = n['procedure']
            rows.append([lit(n['name']), arguments(p), 'prolog' if p.get('prolog') else '',
                         esc(line_of('procedure', n['name']))])
        out.append(table([5, 2, 2, 10], ['Procedure', 'Arguments', 'Defined in', 'What it gives'], rows))
    return '\n\n'.join(out)

def external_table():
    rows = []
    for e in external():
        if e.startswith('ISO/IEC 10179'): continue
        rows.append([lit(e.rsplit('::', 1)[1]), lit(e)])
    return table([3, 9], ['Procedure', 'Public identifier'], rows)

def classes_list():
    out = ['<variablelist>']
    for n in sorted(classes(), key=lambda n: n['name']):
        c = n['class']
        out.append('  <varlistentry>')
        out.append(f'    <term>{lit(n["name"])}</term>')
        out.append('    <listitem>')
        text = esc(line_of('class', n['name']))
        if c.get('atomic'): text += ' It takes no content.'
        out.append(f'      <para>{text.strip()}</para>')
        if c['characteristics']:
            own = ', '.join(lit(x + ':') for x in c['characteristics'])
            out.append(f'      <para>Its own characteristics: {own}.</para>')
        out.append('    </listitem>')
        out.append('  </varlistentry>')
    out.append('</variablelist>')
    return '\n'.join(out)

def own_table():
    rows = []
    where = own_characteristics()
    for name in sorted(where):
        cs = where[name]
        shown = ', '.join(lit(c) for c in cs) if len(cs) <= 4 else f'{len(cs)} classes'
        rows.append([lit(name + ':'), shown, esc(line_of('characteristic', name))])
    return table([4, 4, 8], ['Characteristic', 'Of', 'What it says'], rows)

def kind_of(name):
    """What the language server calls the value of an inherited characteristic."""
    what = load()[2].get(('characteristic', name), '')
    m = re.match(r'inherited characteristic, (.*?)(?:, initially .*)?$', what)
    return m.group(1) if m else ''

def inherited_tables():
    groups = {}
    for n in sorted(inherited(), key=lambda n: n['name']):
        groups.setdefault(n['name'][0], []).append(n)
    # a table for a few letters at a time
    spans, out = [('a', 'c'), ('d', 'f'), ('g', 'k'), ('l', 'l'), ('m', 'r'), ('s', 'z')], []
    for a, b in spans:
        rows = []
        for key in sorted(groups):
            if not (a <= key <= b): continue
            for n in groups[key]:
                name, i = n['name'], n['inherited']
                value = kind_of(name)
                symbols = load()[3].get(('characteristic', name), [])
                # where the server has no list of its own it offers every
                # symbol the engine knows: that says nothing of this one
                if set(symbols) <= {'#t', '#f'} or len(symbols) > 15: symbols = []
                if symbols:
                    value = ' '.join(lit(s) for s in symbols)
                value = value[:1].upper() + value[1:] if value and not symbols else value
                initial = lit(i['initial']) if i.get('initial') else ''
                text = esc(line_of('characteristic', name))
                if i.get('ignored'): text = (text + ' Read and not acted on.').strip()
                rows.append([lit(name + ':'), value, initial, text])
        if rows:
            out.append(table([5, 5, 2, 7], ['Characteristic', 'Value', 'Initially', 'What it says'], rows))
    return '\n\n'.join(out)

def words(items):
    return ', '.join(lit(x) for x in items)

def ref(arg):
    parts = arg.split()
    what = parts[0]
    if what == 'count': return str(count(parts[1]))
    if what == 'forms': return forms_table()
    if what == 'procedures': return procedures_tables()
    if what == 'external': return external_table()
    if what == 'classes': return classes_list()
    if what == 'own': return own_table()
    if what == 'inherited': return inherited_tables()
    if what == 'symbols': return words(sorted(load()[0]['symbols']))
    if what == 'units': return words(load()[0]['units'])
    if what == 'prolog-values': return words(prolog_values())
    if what == 'characters': return words(load()[0]['characters'][:int(parts[1])])
    raise SystemExit(f'reference: no table {what}')

if __name__ == '__main__':
    knowledge, said, called, symbols, own = load()
    for kind, pick in (('form', forms()), ('procedure', procedures()), ('class', classes()),
                       ('characteristic', [{'name': x} for x in
                                           sorted(set(own_characteristics()) | {n['name'] for n in inherited()})])):
        without = [n['name'] for n in pick if not line_of(kind, n['name'])]
        print(f'{kind}: {len(pick)} names, {len(without)} without a line', *without)
