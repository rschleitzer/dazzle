#!/usr/bin/env python3
"""index.py -- the index terms of the chapters.

The index of the book is made by the stylesheet from the index terms of the
document, and the index terms are laid into the chapters here, when build.py
makes them from their templates -- none is written by hand in a template:

- a form, a procedure, a flow object class or a characteristic (what the
  engine says of its language, as the appendices of reference have it, and
  the names of src/index.txt) wherever a section names it in its text, once
  for each section; in the section whose title names it, as the place to
  read first;
- an option of the command line likewise;
- a term a chapter introduces (firstterm), as the place to read first;
- what src/index.txt says a section is about, at the head of that section.

The rows of the appendices get their terms from reference.py (term()).
Run by itself this file says what src/index.txt names and no chapter has.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reference

S = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def esc(t):
    return t.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')

def term(primary, secondary=None, tag=None, preferred=False, sortas=None):
    """One index term. `primary` is text; `tag` the element it is set in."""
    shown = f'<{tag}>{esc(primary)}</{tag}>' if tag else esc(primary)
    how = ' significance="preferred"' if preferred else ''
    key = f' sortas="{esc(sortas)}"' if sortas else ''
    second = f'<secondary>{esc(secondary)}</secondary>' if secondary else ''
    return f'<indexterm{how}><primary{key}>{shown}</primary>{second}</indexterm>'

def filed(name):
    """What a name is filed by, where that is not the name: word by word --
    a hyphen and the arrow of a conversion count as a space, so that
    add-char-properties stands before address? --, and every other sign
    by its number, as a word of its own. The stylesheet knows the order of
    letters and digits; what it does not know it files in the order of the
    document, and then color: of two chapters would not be one line."""
    if not any(c.isalnum() for c in name):
        return ' '.join('%03d' % ord(c) for c in name)
    words = name.replace('->', ' ').replace('-', ' ')
    words = ''.join(c if c.isalnum() or c == ' ' else ' %03d ' % ord(c) for c in words)
    words = ' '.join(words.split())
    return words if words != name else None

def named(name, preferred=False):
    """The term of a name of the language, as the appendices file it."""
    return term(name, tag='literal', preferred=preferred, sortas=filed(name))

def optioned(name, preferred=False):
    """The term of an option: filed by its letters, and a capital letter
    apart from the small one (the stylesheet files both as one)."""
    word = name.lstrip('-')
    if len(word) == 1 and word.isupper(): word = word.lower() + ' capital'
    return term(name, tag='option', preferred=preferred, sortas=word)

_loaded = None
def load():
    global _loaded
    if _loaded: return _loaded
    plain = {n['name'] for n in reference.names()
             if ('form' in n or 'procedure' in n or 'class' in n) and not n['name'].startswith('__')}
    characteristics = {n['name'] for n in reference.inherited()} | set(reference.own_characteristics())
    # and what the engine has beyond the standard
    plain |= {reference.short(e) for what in ('procedures', 'flow-object-classes')
              for e in reference.extensions(what)}
    characteristics |= {reference.short(e) for e in reference.extensions('characteristics')}
    characteristics |= {c for e in reference.extensions('flow-object-classes') for c in e['characteristics']}
    first, sections, sees, kind = {}, {}, [], None
    for line in open(os.path.join(S, 'src', 'index.txt')):
        line = line.rstrip('\n')
        if not line or line.startswith('#'): continue
        m = re.fullmatch(r'\[(\w+)\]', line)
        if m: kind = m.group(1); continue
        if kind == 'name':
            if line.endswith(':'): characteristics.add(line[:-1])
            else: plain.add(line)
            continue
        key, value = line.split('\t')
        if kind == 'firstterm': first[key] = value
        elif kind == 'section':
            for sid in value.split():
                sections.setdefault(sid, []).append(key)
        elif kind == 'see': sees.append((key, value))
        else: raise SystemExit(f'src/index.txt: no kind for {line}')
    _loaded = (plain, characteristics, first, sections, sees)
    return _loaded

def parts(text):
    """'a; b' -> ('a', 'b')"""
    a, _, b = text.partition('; ')
    return a, (b or None)

def of_literal(text):
    """The term a name in the text is filed under, or None."""
    plain, characteristics, first, sections, sees = load()
    if text.endswith(':') and text[:-1] in characteristics: return text
    if text in plain: return text
    if text in characteristics: return text + ':'
    return None

def option_word(text):
    word = text.split()[0] if text.split() else ''
    word = word.split('=')[0]
    m = re.fullmatch(r'(-[A-Za-z0-9]|--[a-z][a-z-]*)', word)
    return m.group(1) if m else None

_options = None
def of_option(text):
    """The option of the engine a text names, or None: the options are
    those the chapter on the command line names, and the language
    server's one. Another program's option has no term."""
    global _options
    if _options is None:
        chapter = open(os.path.join(S, 'src', 'command-line.xml')).read()
        _options = {option_word(x) for x in re.findall(r'<option>([^<]+)</option>', chapter)} | {'--knowledge'}
    word = option_word(text)
    return word if word in _options else None

# What is looked at in a chapter, in its order.
TOKEN = re.compile(
    r'(?P<listing><(programlisting|screen)\b.*?</(?:programlisting|screen)>)'
    r'|(?P<title><title>.*?</title>)'
    r'|(?P<section><(?:section|chapter|appendix)\b[^>]*>)'
    r'|(?P<para><(?:para|entry)\b[^>]*>)'
    r'|(?P<name><(literal|code)>(?P<text>[^<]+)</(?:literal|code)>)'
    r'|(?P<option><option>(?P<otext>[^<]+)</option>)'
    r'|(?P<first><firstterm>(?P<ftext>[^<]+)</firstterm>)', re.S)

SEEN = {'sections': set(), 'first': set()}

# A page of the book holds some three thousand characters. Of two terms
# filed alike that stand less than that apart one goes: the index would say
# one page twice (the stylesheet cannot look at the number of a page). The
# one that stays is the place to read first, else the earlier.
NEAR = 3000

TERM = re.compile(r'<indexterm( significance="preferred")?><primary[^>]*>(.*?)</primary>'
                  r'(?:<secondary>(.*?)</secondary>)?</indexterm>', re.S)

def thinned(t):
    """The chapter without the terms that would say a page again."""
    found, at, length = [], 0, 0
    for m in TERM.finditer(t):
        length += len(re.sub(r'<[^>]+>', '', t[at:m.start()])); at = m.end()
        key = (re.sub(r'<[^>]+>', '', m.group(2)), m.group(3))
        found.append([m, key, bool(m.group(1)), length, True])
    by_key = {}
    for f in found: by_key.setdefault(f[1], []).append(f)
    for same in by_key.values():
        # the preferred ones first decide, then the others in their order
        for f in sorted(same, key=lambda f: (not f[2], f[3])):
            if any(g is not f and g[4] and abs(g[3] - f[3]) < NEAR and
                   (g[2], -g[3]) > (f[2], -f[3]) for g in same):
                f[4] = False
    out, at = [], 0
    for m, key, preferred, where, stays in found:
        out.append(t[at:m.start()])
        if stays: out.append(m.group(0))
        at = m.end()
    out.append(t[at:])
    return ''.join(out)

def indexed(chapter, t, sees_here=False):
    """The chapter with its index terms."""
    plain, characteristics, first, sections, sees = load()
    out, at = [], 0
    seen = set()          # what this section has a term for
    pending = []          # terms for the head of the next paragraph
    for m in TOKEN.finditer(t):
        out.append(t[at:m.end()]); at = m.end()
        if m.group('listing'): continue
        if m.group('section'):
            seen = set()
            sid = re.search(r'xml:id="([^"]+)"', m.group('section'))
            if sid:
                SEEN['sections'].add(sid.group(1))
                for what in sections.get(sid.group(1), []):
                    a, b = parts(what)
                    pending.append(term(a, b))
        elif m.group('title'):
            # what the title names is read here first
            for n in re.finditer(r'<(?:literal|code)>([^<]+)</(?:literal|code)>', m.group('title')):
                name = of_literal(n.group(1).strip())
                if name and name not in seen:
                    seen.add(name); pending.append(named(name, preferred=True))
            for n in re.finditer(r'<option>([^<]+)</option>', m.group('title')):
                name = of_option(n.group(1))
                if name and name not in seen:
                    seen.add(name); pending.append(optioned(name, preferred=True))
        elif m.group('para'):
            if sees_here:
                for a, b in sees:
                    pending.append(f'<indexterm><primary>{esc(a)}</primary><see>{esc(b)}</see></indexterm>')
                sees_here = False
            out.extend(pending); pending = []
        elif m.group('name'):
            name = of_literal(' '.join(m.group('text').split()))
            if name and name not in seen:
                seen.add(name); out.append(named(name))
        elif m.group('option'):
            name = of_option(m.group('otext'))
            if name and name not in seen:
                seen.add(name); out.append(optioned(name))
        elif m.group('first'):
            text = ' '.join(m.group('ftext').split())
            SEEN['first'].add(text); SEEN['first'].add(f'{chapter}:{text}')
            what = first.get(f'{chapter}:{text}', first.get(text, text))
            if what != '-':
                a, b = parts(what)
                out.append(term(a, b, preferred=True))
    out.append(t[at:])
    if pending: raise SystemExit(f'{chapter}: index terms without a paragraph to stand in')
    return ''.join(out)

if __name__ == '__main__':
    # what the table names and the chapters do not have
    import glob
    plain, characteristics, first, sections, sees = load()
    ids, terms = set(), set()
    for f in glob.glob(os.path.join(S, 'src', '*.xml')):
        text = open(f).read()
        ids |= set(re.findall(r'xml:id="([^"]+)"', text))
        terms |= {' '.join(x.split()) for x in re.findall(r'<firstterm>([^<]+)</firstterm>', text)}
    bad = [s for s in sections if s not in ids]
    bad += [k for k in first if k.split(':')[-1] not in terms]
    for b in bad: print('src/index.txt:', b, 'is in no chapter')
    # a term of the table that is filed as a name of the language is: the
    # stylesheet would make one line of the two
    names = {(filed(n) or n).lower(): n for n in plain} | {(filed(n + ':') or n + ':').lower(): n + ':' for n in characteristics}
    said = {parts(k)[0] for ks in sections.values() for k in ks} | {parts(v)[0] for v in first.values()} | {a for a, b in sees}
    said |= {x for x in terms if x not in first and not any(k.endswith(':' + x) for k in first)}
    for s in sorted(said):
        if s.lower() in names and s != '-':
            print('src/index.txt:', repr(s), 'is filed as the name', names[s.lower()]); bad.append(s)
    print(len(sections), 'sections,', len(first), 'first terms,', len(sees), 'references,',
          len(plain) + len(characteristics), 'names')
    sys.exit(1 if bad else 0)
