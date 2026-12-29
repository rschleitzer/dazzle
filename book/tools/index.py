#!/usr/bin/env python3
"""index.py -- the index terms of the chapters.

The index of a book is made by the stylesheet from the index terms of that
book, and the index terms are laid into the chapters here, when build.py
makes them from their templates -- none is written by hand in a template
of Installation or of the User's Guide. (The chapters of the Developer's
Guide, dev-*.xml, are written with their terms in them, and a template of
one keeps them as they stand.) The document is a set of books, and each
book has an index of its own: a term stands in the book its section is
in, and a word that only refers to another says which books it is for.
What an index has is said in src/index.txt, and by the engine:

- every form, procedure, flow object class and characteristic the engine
  says its language has is ONE line of the index, with its row in the
  appendices of reference as a place (reference.py asks named() for the
  term of a row). Beyond the row it has the places src/index.txt names
  ([place]) -- the sections that explain it, not those that use it --,
  each where the section first names it, and the section whose title names
  it. One of them may be the place to read first: it is printed bold;
- an option of the command line and a variable of the environment
  likewise, without a row;
- a notion has the sections src/index.txt says are about it ([section]:
  the term at the head of the section, or over the whole of it as a
  range) and the paragraphs it names ([paragraph]);
- a term a chapter introduces (firstterm) is the place to read first of
  what src/index.txt files it under;
- a word that only refers to another ([see]), in the first chapter of
  each book it is for.

A name of the language is set in the index as the text sets it (literal,
option), so that a name is told from a notion at a glance; a name that is
one plain word says what it is behind it -- "if (form)", "table (flow object
class)" --, and so do the two names that are two things, element and id.

Run by itself this file holds src/index.txt against the templates, and the
chapters as they lie against what an index is to be, each book of the set
by itself: it says a section or a name the table has and no chapter, a text
filed with two kinds of markup, a range that does not end, and counts what
a reader would trip over -- with the book before each line, and a line of
numbers for each book at the end. `index.py <book> ...` (install, user,
developer) measures those books alone.

A set in another language has a table of its own, src/<language>/index.txt,
and build.py lays the terms of a chapter <language>/<name> from that one.
Its form is the same, with the IDs, the names and the flags of the English
one; the terms are the language's, the words of [firstterm] and
[paragraph] are those its chapters say, and what a name is may stand in
either language ("element (form)"). What is said behind a name of the
language comes from src/<language>/words.txt (reference.py). Such a set is
measured as the English one is, and held against it: a chapter has its
index terms in the same places, section by section and block by block; the
words that only refer to another are the language's own and are counted,
not held. Run by itself this file does that for every language that has a
set beside the English one; `index.py <language> [<book> ...]` for that
language alone, whether it has its set yet or not.
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reference

S = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SET = 'dazzle-book.xml'

# The table that is read: src/index.txt, or that of another language.
LANGUAGE = ''
def use(language):
    """The table of a language ('' or 'en': the English one) from here on."""
    global LANGUAGE, _loaded, _kinds
    language = '' if language == 'en' else language
    reference.use(language)
    if language != LANGUAGE:
        LANGUAGE, _loaded, _kinds = language, None, None

def table():
    return os.path.join('src', LANGUAGE, 'index.txt') if LANGUAGE else os.path.join('src', 'index.txt')

_books = None
def books():
    """The books of the set, in its order: [(name, [chapters])] -- a book
    by its xml:id without the "book-", its chapters by their entities."""
    global _books
    if _books is None:
        text = re.sub(r'<!--.*?-->', '', open(os.path.join(S, SET), encoding='utf-8').read(), flags=re.S)
        _books = [(m.group(1), re.findall(r'&([\w.-]+);', m.group(2)))
                  for m in re.finditer(r'<book\b[^>]*\bxml:id="book-([\w.-]+)"[^>]*>(.*?)</book>', text, re.S)]
        if not _books: raise SystemExit(f'{SET}: no book with an xml:id that begins with book-')
    return _books

def book_of(chapter):
    """The book a chapter is in, or None."""
    for name, chapters in books():
        if chapter in chapters: return name
    return None

# The book a word of [see] is for where its line names none.
SEES_IN = 'user'

# The books whose index terms are written in their chapters, by whoever
# writes a chapter. Two measures are not taken of them. A term that has one
# place and says it is the one to read first: whether another chapter
# names the thing too is not for the writer of one chapter to know, and
# the mark is right again the day another does. And a primary with more
# than seven secondaries: "tests" has one for every piece that has tests,
# and that is the line a reader of such a book looks for.
BY_HAND = ('developer',)

def esc(t):
    return t.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')

# What a term of src/index.txt may be marked up with: what the chapters
# mark such a thing up with.
MARKUP = ('literal', 'option', 'filename', 'command', 'replaceable')

def shown(text):
    """A part of a term as XML: text, and the few elements a name is set in."""
    out, at = [], 0
    for m in re.finditer(r'<(/?)(\w+)>', text):
        if m.group(2) not in MARKUP: raise SystemExit(f'{table()}: {text}: no markup for a term: {m.group(2)}')
        out.append(esc(text[at:m.start()])); out.append(m.group(0)); at = m.end()
    out.append(esc(text[at:]))
    return ''.join(out)

def term(primary, secondary=None, preferred=False, more=''):
    """One index term; its parts are XML already. No term says what it is
    sorted as: the stylesheet files a term by its letters, whatever signs
    stand in it or before it, and keeps apart what differs in a capital or
    a sign."""
    how = ' significance="preferred"' if preferred else ''
    second = f'<secondary>{secondary}</secondary>' if secondary else ''
    return f'<indexterm{how}{more}><primary>{primary}</primary>{second}</indexterm>'

def parts(text):
    """'a; b' -> ('a', 'b')"""
    a, _, b = text.partition('; ')
    return a, (b or None)

def written(what, preferred=False, more=''):
    """The term of a line of src/index.txt: 'a' or 'a; b'."""
    a, b = parts(what)
    return term(shown(a), shown(b) if b else None, preferred, more)

# ---- the names of the language --------------------------------------------

# A name that is one plain word says what it is ("list (procedure)"), and
# so does a name that is two things; False: only the latter.
QUALIFY_WORDS = True

# What a name of the engine is; in another language src/<language>/words.txt
# says each.
KINDS = ('form', 'procedure', 'flow object class', 'characteristic')

def kind_shown(kind):
    """A kind as the index says it (what [name] says is the language's)."""
    return reference.word(kind) if kind in KINDS else kind

_kinds = None
def kinds():
    """name -> what it is, in the words of the index; a characteristic by
    its name with the colon."""
    global _kinds
    if _kinds is not None: return _kinds
    k = {}
    def add(name, what):
        if what not in k.setdefault(name, []): k[name].append(what)
    for n in reference.names():
        if n['name'].startswith('__'): continue
        if 'form' in n: add(n['name'], 'form')
        if 'procedure' in n: add(n['name'], 'procedure')
        if 'class' in n: add(n['name'], 'flow object class')
    for e in reference.extensions('procedures'): add(reference.short(e), 'procedure')
    for e in reference.extensions('flow-object-classes'): add(reference.short(e), 'flow object class')
    characteristics = {n['name'] for n in reference.inherited()} | set(reference.own_characteristics())
    characteristics |= {reference.short(e) for e in reference.extensions('characteristics')}
    characteristics |= {c for e in reference.extensions('flow-object-classes') for c in e['characteristics']}
    for c in characteristics: k[c + ':'] = ['characteristic']
    for name, what in load()[0].items(): k.setdefault(name, [what or 'variable'])
    _kinds = k
    return k

def named(name, kind=None, preferred=False):
    """The term of a name of the language: `kind` is what it is here, for
    a name that is two things."""
    what = kinds().get(name)
    if not what: raise SystemExit(f'index: the engine has no {name}')
    if kind is None:
        if len(what) > 1: raise SystemExit(f'index: {name} is {" and ".join(what)}: which is meant?')
        kind = what[0]
    elif kind not in what: raise SystemExit(f'index: {name} is no {kind}')
    if load()[0].get(name): said = True          # src/index.txt says what it is
    elif what == ['variable']: said = False
    else: said = len(what) > 1 or (QUALIFY_WORDS and re.fullmatch(r'[a-z]+', name) is not None)
    return term(f'<literal>{esc(name)}</literal>' + (f' ({kind_shown(kind)})' if said else ''), preferred=preferred)

def optioned(name, preferred=False):
    """The term of an option."""
    return term(f'<option>{esc(name)}</option>', preferred=preferred)

def key_of(text):
    """A line of [place]: 'name' or 'name (kind)' -> (name, kind or None)."""
    m = re.fullmatch(r'(\S+) \(([^\W\d_][\w -]*)\)', text)
    if not m: return text, None
    # (in another language it may be said in that one)
    return m.group(1), next((k for k in KINDS if LANGUAGE and kind_shown(k) == m.group(2)), m.group(2))

def flagged(word):
    """'id', 'id!', 'id+', 'id!+' -> (id, read first, a range)"""
    m = re.fullmatch(r'([\w.-]+?)([!+]*)', word)
    if not m: raise SystemExit(f'{table()}: no section: {word}')
    return m.group(1), '!' in m.group(2), '+' in m.group(2)

_loaded = None
def load():
    """The table: (names, first, sections, places, paragraphs, sees).
    names: name -> what it is, or None;
    sections: id -> [(term, read first, range)]; places: id -> [(name,
    kind, read first)]; paragraphs: id -> [(term, read first, words)]; sees:
    [(word, what it refers to, the books it is for)]"""
    global _loaded
    if _loaded: return _loaded
    names, first, sections, places, paragraphs, sees, kind = {}, {}, {}, {}, {}, [], None
    if not os.path.exists(os.path.join(S, table())):
        raise SystemExit(f'{table()} is not there: the table the index terms of "{LANGUAGE}" are laid from')
    least = {'name': 1, 'firstterm': 2, 'section': 2, 'place': 2, 'paragraph': 3, 'see': 2}
    for line in open(os.path.join(S, table()), encoding='utf-8'):
        line = line.rstrip('\n')
        if not line or line == '#' or line.startswith('# '): continue
        m = re.fullmatch(r'\[(\w+)\]', line)
        if m: kind = m.group(1); continue
        fields = line.split('\t')
        if len(fields) < least.get(kind, 0): raise SystemExit(f'{table()}: [{kind}] a line with too few tabs: {line}')
        if kind == 'name':
            names[fields[0]] = fields[1] if len(fields) > 1 else None
        elif kind == 'firstterm':
            first[fields[0]] = (fields[1], len(fields) > 2 and fields[2] == 'plain')
        elif kind == 'section':
            for word in fields[1].split():
                sid, read_first, ranged = flagged(word)
                sections.setdefault(sid, []).append((fields[0], read_first, ranged))
        elif kind == 'place':
            for word in fields[1].split():
                sid, read_first, ranged = flagged(word)
                places.setdefault(sid, []).append(key_of(fields[0]) + (read_first,))
        elif kind == 'paragraph':
            sid, read_first, ranged = flagged(fields[1])
            paragraphs.setdefault(sid, []).append((fields[0], read_first, ' '.join(fields[2].split())))
        elif kind == 'see':
            sees.append((fields[0], fields[1], fields[2].split() if len(fields) > 2 else [SEES_IN]))
            for book in sees[-1][2]:
                if book not in [name for name, chapters in books()]:
                    raise SystemExit(f'{table()}: [see] {fields[0]}: the set has no book {book}')
        else: raise SystemExit(f'{table()}: no kind for {line}')
    _loaded = (names, first, sections, places, paragraphs, sees)
    return _loaded

def of_literal(text):
    """The name of the language a piece of the text names, or None: the
    name itself, a characteristic with or without its colon, or a call
    written out, which names what is called."""
    k = kinds()
    text = ' '.join(text.split())
    if text in k: return text
    if text + ':' in k and k[text + ':'] == ['characteristic']: return text + ':'
    m = re.match(r'\(([^\s()]+)[\s)]', text)
    if m and m.group(1) in k: return m.group(1)
    return None

def option_word(text):
    word = text.split()[0] if text.split() else ''
    word = word.split('=')[0]
    m = re.fullmatch(r'(-[A-Za-z0-9]|--[a-z][a-z-]*)', word)
    return m.group(1) if m else None

_options = None
def options():
    """The options of the engine: those the chapter on the command line
    names, and the language server's one. Another program's option has no
    term."""
    global _options
    if _options is None:
        chapter = open(os.path.join(S, 'src', 'command-line.xml'), encoding='utf-8').read()
        _options = {option_word(x) for x in re.findall(r'<option>([^<]+)</option>', chapter)} | {'--knowledge'}
        _options.discard(None)
    return _options

def of_option(text):
    """The option of the engine a text names, or None."""
    word = option_word(text)
    return word if word in options() else None

# What is looked at in a chapter, in its order.
TOKEN = re.compile(
    r'(?P<listing><(programlisting|screen)\b.*?</(?:programlisting|screen)>)'
    r'|(?P<term><indexterm\b.*?</indexterm>)'
    r'|(?P<title><title>.*?</title>)'
    r'|(?P<section><(?:section|chapter|appendix)\b[^>]*>)'
    r'|(?P<end></(?:section|chapter|appendix)>)'
    r'|(?P<para><(?P<block>para|entry|term)\b[^>]*>)'
    r'|(?P<close></(?P<closed>para|entry|term)>)'
    r'|(?P<name><(literal|code)>(?P<text>[^<]+)</(?:literal|code)>)'
    r'|(?P<option><option>(?P<otext>[^<]+)</option>)'
    r'|(?P<first><firstterm>(?P<ftext>[^<]+)</firstterm>)', re.S)

def plain(xml):
    """What a paragraph says, to find it by its words."""
    xml = re.sub(r'<indexterm\b.*?</indexterm>', '', xml, flags=re.S)
    xml = re.sub(r'<[^>]+>', '', xml)
    xml = xml.replace('&lt;', '<').replace('&gt;', '>').replace('&amp;', '&')
    return ' '.join(xml.split())

SEEN = {'sections': set(), 'first': set()}

def first_chapters(templates):
    """book -> the first of its chapters that has a template: where the
    words that only refer to another are laid."""
    return {book: next((c for c in chapters if c in templates), None) for book, chapters in books()}

def indexed(chapter, t, sees_here=None):
    """The chapter with its index terms; sees_here: the book whose words
    that only refer to another are laid into this chapter, or None."""
    names, first, sections, places, paragraphs, sees = load()
    tokens = list(TOKEN.finditer(t))

    def name_of(m):
        if m.group('name'): return of_literal(m.group('text'))
        return of_option(m.group('otext'))

    # A first look: which token begins the paragraph a term is to stand in,
    # where a name is first named in a section that explains it, and where
    # a section ends that is a range.
    before = {}           # token number -> terms to stand right before it
    behind = {}           # token number -> terms to stand right behind it
    open_now, head_of, last_close, counted = [], {}, {}, {}
    wanted = {}           # (section, name, kind) -> read first; taken out when placed
    words = {}            # section -> [[term, read first, words, placed]]
    unsaid = []           # the lines of [paragraph] that find nothing
    def range_id(sid):
        counted[sid] = counted.get(sid, 0) + 1
        return f'ix.{sid}.{counted[sid]}'
    for n, m in enumerate(tokens):
        if m.group('section'):
            sid = re.search(r'xml:id="([^"]+)"', m.group('section'))
            sid = sid.group(1) if sid else f'?{n}'
            open_now.append(sid)
            SEEN['sections'].add(sid)
            for name, kind, read_first in places.get(sid, []): wanted[sid, name, kind] = read_first
            words[sid] = [[what, read_first, text, False] for what, read_first, text in paragraphs.get(sid, [])]
        elif m.group('end'):
            sid = open_now.pop()
            for (s, name, kind), read_first in list(wanted.items()):
                if s != sid: continue
                # explained here and named only in a listing or a title:
                # at the head of the section
                if sid not in head_of: raise SystemExit(f'{chapter}: {sid} has no paragraph for {name}')
                made = optioned(name, read_first) if option_word(name) == name else named(name, kind, read_first)
                behind.setdefault(head_of[sid], []).append(made)
                del wanted[s, name, kind]
            for what, read_first, text, placed in words.get(sid, []):
                if not placed: unsaid.append(f'{table()}: [paragraph] {what}: {sid} has no paragraph that says: {text}')
            ranges = [(what, read_first) for what, read_first, ranged in sections.get(sid, []) if ranged]
            if ranges and sid not in last_close: raise SystemExit(f'{chapter}: {sid} has no paragraph to end a range in')
            for what, read_first in ranges:
                rid = range_id(sid)
                behind.setdefault(head_of[sid], []).append(
                    written(what, read_first, f' class="startofrange" xml:id="{rid}"'))
                before.setdefault(last_close[sid], []).append(f'<indexterm class="endofrange" startref="{rid}"/>')
        elif m.group('para'):
            if m.group('block') != 'term':
                for sid in open_now:
                    head_of.setdefault(sid, n)
            # the paragraph by its words: this one, to where it ends
            waiting = [w for sid in open_now for w in words.get(sid, []) if not w[3]]
            if waiting:
                end = re.compile(r'</(?:para|entry|term)>').search(t, m.end())
                said = plain(t[m.end():end.start() if end else len(t)])
                for w in waiting:
                    if w[2] in said:
                        w[3] = True
                        behind.setdefault(n, []).append(written(w[0], w[1]))
        elif m.group('close'):
            if m.group('closed') != 'term':
                for sid in open_now: last_close[sid] = n
        elif m.group('name') or m.group('option'):
            name = name_of(m)
            if name:
                for (sid, wname, kind) in list(wanted):
                    if wname == name and sid in open_now:
                        read_first = wanted.pop((sid, wname, kind))
                        made = optioned(name, read_first) if m.group('option') else named(name, kind, read_first)
                        before.setdefault(n, []).append(made)
    if unsaid: raise SystemExit('\n'.join(unsaid))
    # The sections' own terms, at the head of each.
    for sid, n in head_of.items():
        for what, read_first, ranged in sections.get(sid, []):
            if not ranged: behind.setdefault(n, []).insert(0, written(what, read_first))
    for sid in words:
        if sections.get(sid) and sid not in head_of:
            raise SystemExit(f'{chapter}: {sid} has no paragraph for its terms')

    out, at = [], 0
    stack, titled = [], []     # the open sections; names a title names, for the next paragraph
    for n, m in enumerate(tokens):
        out.append(t[at:m.start()]); at = m.end()
        out.extend(before.get(n, []))
        out.append(m.group(0))
        if m.group('section'):
            sid = re.search(r'xml:id="([^"]+)"', m.group('section'))
            stack.append(sid.group(1) if sid else '?')
        elif m.group('end'):
            stack.pop()
        elif m.group('title'):
            # what a title names is read there first, unless the table says
            # another place is, or names the section itself for it
            here = {(name, kind) for name, kind, read_first in places.get(stack[-1], [])} if stack else set()
            for x in re.finditer(r'<(literal|code|option)>([^<]+)</\1>', m.group('title')):
                name = of_option(x.group(2)) if x.group(1) == 'option' else of_literal(x.group(2))
                if not name or any(h[0] == name for h in here): continue
                elsewhere = any(p[0] == name and p[2] for ps in places.values() for p in ps)
                what = kinds().get(name, [None])
                if len(what) > 1: raise SystemExit(f'{chapter}: a title names {name}; {table()} must say which is meant')
                titled.append(optioned(name, not elsewhere) if x.group(1) == 'option' else named(name, None, not elsewhere))
        elif m.group('para') and m.group('block') != 'term':
            if sees_here:
                for a, b, where in sees:
                    if sees_here not in where: continue
                    pa, pb = parts(a)
                    second = f'<secondary>{shown(pb)}</secondary>' if pb else ''
                    out.append(f'<indexterm><primary>{shown(pa)}</primary>{second}<see>{shown(b)}</see></indexterm>')
                sees_here = None
            out.extend(titled); titled = []
        elif m.group('first'):
            text = ' '.join(m.group('ftext').split())
            SEEN['first'].add(text); SEEN['first'].add(f'{chapter}:{text}')
            what, is_plain = first.get(f'{chapter}:{text}', first.get(text, (text, False)))
            if what != '-':
                out.append(written(what, not is_plain))
        out.extend(behind.get(n, []))
    out.append(t[at:])
    if titled: raise SystemExit(f'{chapter}: index terms without a paragraph to stand in')
    return ''.join(out)

# ---- held against the templates and the chapters ---------------------------

TERM = re.compile(r'<indexterm\b([^>]*?)(?:/>|>(.*?)</indexterm>)', re.S)

def check(asked=(), language=''):
    import glob, collections
    use(language)
    # (what is said of another language has it before it)
    say = f'index: {LANGUAGE}: ' if LANGUAGE else 'index: '
    names, first, sections, places, paragraphs, sees = load()
    bad = []
    ids, terms, where = set(), set(), {}
    for f in glob.glob(os.path.join(S, 'src', LANGUAGE, '*.xml')):
        text = open(f, encoding='utf-8').read()
        chapter = os.path.basename(f)[:-4]
        if book_of(chapter) is None: bad.append(f'{os.path.relpath(f, S)} is the template of no chapter of the set')
        for i in re.findall(r'xml:id="([^"]+)"', text): where[i] = chapter
        ids |= set(re.findall(r'xml:id="([^"]+)"', text))
        terms |= {' '.join(x.split()) for x in re.findall(r'<firstterm>([^<]+)</firstterm>', text)}
    for kind, entries in (('section', sections), ('place', places), ('paragraph', paragraphs)):
        bad += [f'[{kind}] {s} is in no chapter' for s in entries if s not in ids]
    bad += [f'[firstterm] {k} is in no chapter' for k in first if k.split(':')[-1] not in terms]
    for sid, ps in places.items():
        for name, kind, read_first in ps:
            if option_word(name) == name:
                if name not in options(): bad.append(f'[place] {name} is no option of the chapter on the command line')
            elif name not in kinds(): bad.append(f'[place] the engine has no {name}')
    # a name is read first at one place of a book: each book has its index
    for book, chapters in books():
        here = {sid: ps for sid, ps in places.items() if where.get(sid) in chapters}
        for name in sorted({p[0:2] for ps in here.values() for p in ps}):
            n = sum(1 for ps in here.values() for p in ps if p[0:2] == name and p[2])
            if n > 1: bad.append(f'{book}: [place] {name[0]} is read first at {n} places')
    for b in bad: print(say + b)
    failed = len(bad)

    # the chapters as they lie, book by book: what a line of an index is made of
    def text_of(xml): return re.sub(r'<[^>]+>', '', xml)
    said = []
    for book, chapters in books():
        if asked and book not in asked: continue
        bad = []
        lines = collections.defaultdict(lambda: {'places': 0, 'first': 0, 'see': 0})
        markup = collections.defaultdict(set)
        opened, closed, there = set(), set(), 0
        for chapter in chapters:
            f = os.path.join(S, 'chapters', LANGUAGE, chapter + '.xml')
            if not os.path.exists(f): continue
            there += 1
            for m in TERM.finditer(re.sub(r'<!--.*?-->', '', open(f, encoding='utf-8').read(), flags=re.S)):
                attributes, body = m.group(1), m.group(2) or ''
                if 'endofrange' in attributes:
                    closed.add(re.search(r'startref="([^"]+)"', attributes).group(1)); continue
                i = re.search(r'xml:id="([^"]+)"', attributes)
                if i: opened.add(i.group(1))
                key = []
                for part in ('primary', 'secondary'):
                    p = re.search(rf'<{part}[^>]*>(.*?)</{part}>', body, re.S)
                    key.append(' '.join(text_of(p.group(1)).split()) if p else None)
                    # the markup of a part: its tags, without the text
                    if p: markup[key[-1]].add(''.join(re.findall(r'<[^>]+>', p.group(1))))
                line = lines[tuple(key)]
                if re.search(r'<see(also)?\b', body): line['see'] += 1; continue
                line['places'] += 1
                if 'preferred' in attributes: line['first'] += 1
        bad += [f'a range that does not end: {r}' for r in sorted(opened - closed)]
        bad += [f'{text}: filed with and without markup, or with two kinds: {sorted(how)}'
                for text, how in sorted(markup.items()) if len(how) > 1]
        primaries = collections.defaultdict(list)
        for (primary, secondary), line in lines.items(): primaries[primary].append((secondary, line))
        for primary, under in sorted(primaries.items()):
            for secondary, line in under:
                what = primary + (', ' + secondary if secondary else '')
                if line['places'] > 6: bad.append(f'{what}: {line["places"]} places')
                if line['first'] > 1: bad.append(f'{what}: read first at {line["first"]} places')
                if line['places'] and line['see']: bad.append(f'{what}: places, and a see')
            seconds = [s for s, line in under if s]
            own = [line for s, line in under if not s]
            if not seconds and own and own[0]['places'] == 1 and own[0]['first'] and book not in BY_HAND:
                bad.append(f'{primary}: its one place is marked as the one to read first')
            if len(seconds) == 1: bad.append(f'{primary}: one secondary alone, {seconds[0]}')
            if len(seconds) > 7 and book not in BY_HAND: bad.append(f'{primary}: {len(seconds)} secondaries')
            if seconds and own and own[0]['places'] > 1: bad.append(f'{primary}: {own[0]["places"]} places of its own beside its secondaries')
        known = set(primaries) | {f'{p}, {s}' for p, under in primaries.items() for s, line in under if s}
        if there == len(chapters):
            for a, b, for_books in sees:
                if book in for_books and text_of(b) not in known: bad.append(f'[see] {a}: nothing is filed under {text_of(b)}')
        for b in bad: print(f'{say}{book}: {b}')
        failed += len(bad)
        n_lines = sum(len(under) + (0 if any(s is None for s, l in under) else 1) for under in primaries.values())
        said.append((f'{LANGUAGE}: ' if LANGUAGE else '') + f'{book}: {len(primaries)} primaries, {n_lines} lines' + ('' if there == len(chapters) else f' ({len(chapters) - there} of its {len(chapters)} chapters are not there)'))
    for line in said: print(line)
    print(f'{LANGUAGE}: the table:' if LANGUAGE else 'the table:', sum(len(v) for v in sections.values()), 'sections,', sum(len(v) for v in places.values()), 'places of names,',
          sum(len(v) for v in paragraphs.values()), 'paragraphs,', len(first), 'first terms,', len(sees), 'references')
    if LANGUAGE: failed += beside(asked)
    return 1 if failed else 0

# ---- another language beside the English one -------------------------------

BLOCK = re.compile(
    r'<(?P<section>section|chapter|appendix)\b(?P<attributes>[^>]*)>|(?P<end></(?:section|chapter|appendix)>)'
    r'|<(?P<block>para|entry|term|title)\b[^>]*(?<!/)>'
    r'|<indexterm\b(?P<how>[^>]*?)(?:/>|>(?P<body>.*?)</indexterm>)', re.S)

def terms_of(path):
    """The index terms of a chapter where they stand: section -> [the terms
    of each of its own blocks], and how many only refer to another."""
    text = re.sub(r'<!--.*?-->', '', open(path, encoding='utf-8').read(), flags=re.S)
    out, stack, refer = {}, [], 0
    for m in BLOCK.finditer(text):
        if m.group('section'):
            sid = re.search(r'xml:id="([^"]+)"', m.group('attributes'))
            stack.append(sid.group(1) if sid else (stack[-1] if stack else '?'))
            out.setdefault(stack[-1], [[]])
        elif m.group('end'): stack.pop()
        elif not stack: continue
        elif m.group('block'): out[stack[-1]].append([])
        elif 'endofrange' in m.group('how'): continue
        elif re.search(r'<see(also)?\b', m.group('body') or ''): refer += 1
        else:
            said = re.findall(r'<(primary|secondary|tertiary)\b[^>]*>(.*?)</\1>', m.group('body') or '', re.S)
            out[stack[-1]][-1].append(', '.join(' '.join(re.sub(r'<[^>]+>', '', p).split()) for _, p in said))
    return out, refer

def beside(asked=()):
    """The chapters of the language in use against the English ones: how
    many differences there are in where their index terms stand."""
    language = LANGUAGE
    bad, there, held, refer = [], 0, 0, [0, 0]
    for book, chapters in books():
        if asked and book not in asked: continue
        for chapter in chapters:
            ours, theirs = (os.path.join(S, 'chapters', l, chapter + '.xml') for l in ('', language))
            if not os.path.exists(ours) or not os.path.exists(theirs): continue
            there += 1
            (a, x), (b, y) = terms_of(ours), terms_of(theirs)
            refer[0] += x; refer[1] += y
            for sid in a:
                if sid not in b: continue        # (languages.py says it)
                n, m = (sum(len(block) for block in part[sid]) for part in (a, b))
                held += n
                if n != m:
                    bad.append(f'{chapter}: {sid} has {m} index terms, and {n} in English')
                if len(a[sid]) != len(b[sid]):
                    bad.append(f'{chapter}: {sid} has {len(b[sid]) - 1} paragraphs, titles and cells, and {len(a[sid]) - 1} in English')
                    continue
                for at, (o, t) in enumerate(zip(a[sid], b[sid])):
                    if len(o) != len(t):
                        bad.append(f'{chapter}: {sid}, block {at}: ' + (' / '.join(t) or 'no term') + ' -- in English: ' + (' / '.join(o) or 'no term'))
    for x in bad: print(f'index: {language}: {x}')
    print(f'{language}: {there} chapters beside the English ones, {held} index terms, '
          + (f'{len(bad)} differences' if bad else 'each in its place')
          + f'; {refer[1]} words that only refer to another, {refer[0]} in English')
    return len(bad)

if __name__ == '__main__':
    given = sys.argv[1:]
    known = [name for name, chapters in books()]
    languages = ['en'] + reference.languages()
    if given and given[0] not in known and re.fullmatch('[a-z]{2,3}', given[0]):
        languages = [given.pop(0)]
    if any(a not in known for a in given):
        sys.stderr.write(__doc__)
        sys.exit(2)
    # (reference.py asks this module by its name, and this run is __main__)
    import index
    status = 0
    for language in languages:
        try: status |= index.check(given, language)
        except SystemExit as e: print(e); status = 1
    sys.exit(status)
