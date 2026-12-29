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
file says which names have no line and which lines have no name, and ends
with the status 1 where a name of the standard has none (build.py --check
runs it so).
"""
import json, os, re, sys

S = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXPECTED = os.path.join(S, 'examples', '37-reference', 'expected')

def esc(t):
    return t.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')

# the kinds of src/lines.txt for what is beyond the standard, and where the
# engine's answer has them
EXTENSIONS = {'extension-procedure': 'procedures', 'extension-class': 'flow-object-classes',
              'extension-characteristic': 'characteristics'}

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
        m = re.fullmatch(r'\[([\w-]+)\]', line)
        if m: kind = m.group(1); continue
        name, text = line.split('\t')
        if kind.startswith('extension-'):
            if name not in {e['id'].rsplit('::', 1)[1] for e in knowledge['extensions'][EXTENSIONS[kind]]}:
                raise SystemExit(f'src/lines.txt: the engine has no {kind} {name}')
        elif (kind, name) not in said:
            raise SystemExit(f'src/lines.txt: the engine has no {kind} {name}')
        own[kind, name] = text
    _loaded = (knowledge, said, called, symbols, own)
    return _loaded

def line_of(kind, name):
    knowledge, said, called, symbols, own = load()
    return own.get((kind, name)) or said.get((kind, name), '')

def lit(name):
    return f'<literal>{esc(name)}</literal>'

def rich(text):
    """A line of src/lines.txt as XML: a name of a section in braces is a
    reference to it."""
    return re.sub(r' \{([\w-]+)\}', r' (<xref linkend="\1"/>)', esc(text))

def row_of(name, kind=None):
    """A name at the head of its row: the name, and its term for the index
    (`kind`: what the row says it is, for a name that is two things)."""
    import index
    return f'<literal>{esc(name)}</literal>' + index.named(name, kind)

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
    if what == 'external': return len(external())
    if what == 'procedures2': return len([n for n in names() if 'procedure' in n and n.get('option2')])
    if what == 'extension-procedures': return len(extensions('procedures'))
    if what == 'extension-classes': return len(extensions('flow-object-classes'))
    if what == 'extension-characteristics': return len(extensions('characteristics'))
    if what == 'extension-characteristics-own':
        return len([e for e in extensions('characteristics') if owner(e) == 'Dazzle'])
    if what == 'external-standard': return len([e for e in external() if e.startswith('ISO/IEC 10179')])
    raise SystemExit(f'reference: nothing to count as {what}')

def forms_table():
    rows = []
    for n in sorted(forms(), key=lambda n: n['name']):
        rows.append([row_of(n['name'], 'form'), 'with <option>-2</option>' if n.get('option2') else '',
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
            mark = 'prolog' if p.get('prolog') else 'with <option>-2</option>' if n.get('option2') else ''
            rows.append([row_of(n['name'], 'procedure'), arguments(p), mark,
                         esc(line_of('procedure', n['name']))])
        out.append(table([10, 5, 4, 19], ['Procedure', 'Arguments', 'Mark', 'What it gives'], rows))
    return '\n\n'.join(out)

# ---- what is beyond the standard ------------------------------------------

def extensions(what): return load()[0]['extensions'][what]

def owner(e):
    """Whose an extension is: the owner of its public identifier."""
    return e['id'].split('//')[0].replace('UNREGISTERED::', '')

def short(e): return e['id'].rsplit('::', 1)[1]

BACKENDS = {'sgml': 'SGML', 'xml': 'XML', 'rtf': 'RTF', 'tex': 'TeX', 'html': 'HTML', 'mif': 'MIF',
            'pdf': 'PDF', 'fot': 'FOT'}
def under(e):
    """The backends an extension is bound under, in a few words."""
    b = e['backends']
    if len(b) == len(BACKENDS): return 'all'
    if set(b) == {'sgml', 'xml'}: return 'SGML, XML'
    return ', '.join(BACKENDS[x] for x in b)

KINDS = {0: 'A truth value', 1: 'A length', 2: 'A length, or a length with a share of the available space',
         3: 'A symbol', 4: 'A string', 5: 'A number', 21: 'A character, or <literal>#f</literal> for none'}

def external_table():
    rows = []
    for e in sorted(extensions('procedures'), key=short):
        rows.append([row_of(short(e), 'procedure'), esc(owner(e)), arguments(e),
                     rich(line_of('extension-procedure', short(e)))])
    return table([10, 6, 5, 17], ['Procedure', 'Owner', 'Arguments', 'What it gives'], rows)

def extension_classes_table():
    rows = []
    for e in sorted(extensions('flow-object-classes'), key=short):
        text = rich(line_of('extension-class', short(e)))
        if e.get('atomic'): text += ' It takes no content.'
        if e['characteristics']:
            # (they have no row of their own: this is their place)
            import index
            text += ' Its characteristics: ' + ', '.join(lit(x + ':') + index.named(x + ':')
                                                         for x in e['characteristics']) + '.'
        rows.append([row_of(short(e), 'flow object class'), esc(owner(e)), under(e), text.strip()])
    return table([5, 3, 3, 9], ['Class', 'Owner', 'Bound under', 'What it is'], rows)

def extension_characteristics_table():
    rows = []
    for e in sorted(extensions('characteristics'), key=short):
        rows.append([row_of(short(e) + ':'), esc(owner(e)), under(e), KINDS[e['kind']],
                     rich(line_of('extension-characteristic', short(e)))])
    return table([6, 3, 3, 3, 9], ['Characteristic', 'Owner', 'Bound under', 'Value', 'What it says'], rows)

def classes_list():
    out = ['<variablelist>']
    for n in sorted(classes(), key=lambda n: n['name']):
        c = n['class']
        out.append('  <varlistentry>')
        out.append(f'    <term>{row_of(n["name"], "flow object class")}</term>')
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
        rows.append([row_of(name + ':'), shown, esc(line_of('characteristic', name))])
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
                if i.get('set-under'):
                    # the one backend, or the few, the engine gives it to
                    text = (text + ' Set under ' + ', '.join(BACKENDS.get(b, b) for b in i['set-under'])
                            + '; read and not acted on under the other backends.').strip()
                rows.append([row_of(name + ':'), value, initial, text])
        if rows:
            out.append(table([9, 8, 6, 12], ['Characteristic', 'Value', 'Initially', 'What it says'], rows))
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
    if what == 'extension-classes': return extension_classes_table()
    if what == 'extension-characteristics': return extension_characteristics_table()
    if what == 'units2': return words(extensions('units-option2'))
    if what == 'classes': return classes_list()
    if what == 'own': return own_table()
    if what == 'inherited': return inherited_tables()
    if what == 'symbols': return words(sorted(load()[0]['symbols']))
    if what == 'units': return words(load()[0]['units'])
    if what == 'characters': return words(load()[0]['characters'][:int(parts[1])])
    raise SystemExit(f'reference: no table {what}')

if __name__ == '__main__':
    knowledge, said, called, symbols, own = load()
    lacking = 0
    for kind, pick in (('form', forms()), ('procedure', procedures()), ('class', classes()),
                       ('characteristic', [{'name': x} for x in
                                           sorted(set(own_characteristics()) | {n['name'] for n in inherited()})])):
        without = [n['name'] for n in pick if not line_of(kind, n['name'])]
        print(f'{kind}: {len(pick)} names, {len(without)} without a line', *without)
        lacking += len(without)
    for kind, where in EXTENSIONS.items():
        pick = [short(e) for e in extensions(where)]
        without = [n for n in pick if not line_of(kind, n)]
        print(f'{kind}: {len(pick)} names, {len(without)} without a line', *without)
        lacking += len(without)
    sys.exit(1 if lacking else 0)
