// tests/dazzle/session.mjs -- a document set again and again as it is
// edited: the stylesheet read once, and a key set from what the engine
// kept (web/engine.mjs `Session`, web/engine.scaly).
//
//   node session.mjs <built-dir> <pdf-fixtures-dir> <session-dir> [keys]
//
// <built-dir> holds engine.wasm, wasi.mjs, library.mjs and engine.mjs
// (web/build.sh), <pdf-fixtures-dir> is tests/dazzle/pdf, <session-dir>
// tests/dazzle/session.
//
// Checked:
//  - the pages apart (--apart) are the pages of the description as the pdf
//    suite froze it, byte for byte, for every document of that suite; a
//    document set a second time has no page that is other, and the
//    stylesheet was not read for it again; the memory does not grow from
//    one setting of a document to the next;
//  - keys drawn by chance in session/keys.sgml -- a character typed, one
//    taken out, words put in, a piece taken out, in a paragraph, in a
//    phrase of one, beside text joined to it, where a rule takes the white
//    space off, in lines kept as they are, in a cell: after every one the
//    pages the session holds are the pages a run of the whole document as
//    it is then sets, every one, with their origins and the rules that
//    made their lines, their marks and their runs; a key that cannot be
//    set from what is kept says so and changes nothing; and all of it with
//    every released page overwritten (SCALY_POISON);
//  - a key in the title leaves the foot of the pages, which the stylesheet
//    makes of the title as a string, as it was -- and the next setting of
//    the whole document says those pages;
//  - changes that are more than text, drawn by chance in
//    session/sections.sgml (that document in parts, and parts in parts) --
//    paragraphs split and made one, come and gone, notes, marks in a
//    paragraph and in a cell --, each said as `change` takes it and set
//    with what the engine kept: the pages are those of a whole run, but
//    for the numbers of the notes behind a note that came or went; a
//    change in a part is set WITHOUT a rule of what the part is in, every
//    one; the pages behind a change that are the same but for the indexes
//    of their elements are not said, and are those of the whole run when
//    the session is asked for them; a key behind each is set from what is kept then; and all of it
//    with every released page overwritten;
//  - a sequence in which no line ends (inhibit-line-breaks?, bound.sgml
//    of the pdf suite): characters typed before it until it goes to the
//    next line whole, and words typed into it until it is wider than its
//    line and is broken -- after each the pages of a whole run;
//  - footnotes at the foot of the pages (session/footnotes.sgml, whose
//    paragraphs and cells call them, one of them parted over two pages):
//    a key in a footnote, a key in the paragraph that calls one, words put
//    in and taken out before it -- so that a footnote goes to the next
//    page with its line and comes back --, each set from what the engine
//    kept; a footnote come in and gone, the paragraph that calls one split
//    and two made one, a phrase marked in a footnote, each set with what
//    it kept: after every one the pages are those of a whole run, every
//    one, with the parts of the footnotes they say; and all of it with
//    every released page overwritten;
//  - the numbers of elements (session/numbers.dsl: element-number,
//    child-number, element-number-list) where a change processes them:
//    the interpreter keeps where it counted to, and the document changed
//    is another grove -- the pages are those of a whole run after every
//    change, each set with what was kept;
//  - one instance, two output types (session/types.dsl): a transformation
//    run in an engine that has set pages, and pages set in one that has
//    transformed, write what an instance of their own writes -- which
//    backend a run has is said for every run;
//  - a stylesheet with an indirect sosofo (session/indirect.dsl), for
//    which no builder is kept: the document is set, and a key and a change
//    are answered 'whole' as wherever they cannot be set from what is
//    kept, with the session good for the next setting;
//  - what a run in pieces says of a mistake is what a whole run says, on
//    the message stream: no specification named, a file of --locations
//    that cannot be written, named as that file;
//  - the memory, over some hundred changes: a paragraph split and made one
//    again and again, in a document whose document type is a file of two
//    thousand declarations beside it. Every change takes the document
//    type the run before read, and what one leaves is a small part of
//    what a setting takes. Every change is answered as a change: where
//    those before it have left what they may, the session sets the
//    document whole by itself (`whole` of the answer) and says the pages
//    that are other. With room for what the changes leave (32 MB of
//    it): the memory is, to the byte, what it was after the first
//    settings, and such a setting gives all of it back
//    without a new instance -- the stylesheet is read for none. Without
//    room (the changes may leave 32 MB, and the memory grows by them): the
//    session never holds more than a setting, those 32 MB and one change;
//    it gets a new instance for every such setting and at no other
//    time; and what it reserves for a setting is what a setting took,
//    whatever the changes left -- reserving for that as well made each new
//    instance larger than the one before, until the engine answered "no
//    memory". Both ways the pages are those of a whole run at the end and
//    on the way.
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import process from 'node:process';
import { pathToFileURL } from 'node:url';

const [built, fixtures, own, keys_arg = '150'] = process.argv.slice(2);
if (!own) {
  console.log('usage: node session.mjs <built-dir> <pdf-fixtures-dir> <session-dir> [keys]');
  process.exit(2);
}
const { MemoryFiles } = await import(pathToFileURL(resolve(built, 'wasi.mjs')));
const { Engine, Session } = await import(pathToFileURL(resolve(built, 'engine.mjs')));
const module = await WebAssembly.compile(readFileSync(join(built, 'engine.wasm')));
const windows = process.platform === 'win32';
const to_wasi = path => windows && /^[A-Za-z]:[\\/]/.test(path) ? '/' + path.replace(/\\/g, '/') : path;
const to_host = path => windows && /^\/[A-Za-z]:(\/|$)/.test(path) ? path.slice(1, 3) + '/' + path.slice(4) : path;
const decoder = new TextDecoder(), encoder = new TextEncoder();

// the disk under the memory: read when the program first names a file,
// nothing written back
function disk_files() {
  const kind = path => {
    try {
      const s = statSync(to_host(path));
      return s.isDirectory() ? 'dir' : s.isFile() ? 'file' : null;
    } catch {
      return null;
    }
  };
  return new MemoryFiles({}, {
    fallback: path => kind(path) === 'file' ? readFileSync(to_host(path)) : kind(path),
    fallback_kind: kind,
    fallback_list: path => {
      try { return readdirSync(to_host(path)); } catch { return []; }
    },
  });
}
const environment = more => ({ ...Object.fromEntries(Object.entries(process.env).map(([k, v]) => [k, v.includes(';') ? v : to_wasi(v)])), SP_CHARSET_FIXED: 'YES', SP_ENCODING: 'XML', ...more });

const failures = [];
const fail = text => { if (failures.length < 12) failures.push(text); };

// the description of one piece, as `-t canvas` writes it without --apart,
// of what a session holds
const whole = (head, pages) => head.replace('"version":2', '"version":1').replace(/,"pages":\d+\}$/, ',"pages":[')
  + pages.map(bytes => '{' + decoder.decode(bytes).replace(/^\{"page":\d+,/, '')).join(',') + ']}\n';

// ---- the pages apart are the pages ----
const GROUPS = [
  { fonts: '', documents: ['book', 'goto', 'footnotes', 'keeps', 'boxes', 'tables', 'numbers', 'wraps', 'names', 'balance', 'heads'] },
  { fonts: 'fonts', documents: ['fonts', 'kern', 'svg'] },
  { fonts: 'mathfonts', documents: ['math'] },
];
let documents = 0, settings = 0, read = 0;
{
  const work = to_wasi(resolve(fixtures));
  for (const group of GROUPS) {
    const session = new Session(module, { env: environment({ DAZZLE_FONTS: group.fonts }), cwd: work, files: disk_files() });
    for (const d of group.documents) {
      const golden = readFileSync(join(resolve(fixtures), d + '.expected.json'), 'utf8');
      const args = ['-t', 'canvas', '--apart', '-o', `${d}.session.json`, '-d', `${d}.dsl`, `${d}.sgml`];
      let before = session.prepared, memory = 0;
      for (let round = 0; round < 6; round++) {
        const r = await session.set(args);
        settings++;
        if (r.status !== 0) { fail(`${d}: status ${r.status} ${r.stderr.slice(0, 200)}`); break; }
        if (r.stderr !== '') fail(`${d}: says ${JSON.stringify(r.stderr.slice(0, 200))}`);
        if (round === 0 && r.changed.length !== r.count) fail(`${d}: ${r.changed.length} of ${r.count} pages said the first time`);
        if (round > 0 && r.changed.length !== 0) fail(`${d}: ${r.changed.length} pages other the second time`);
        if (whole(r.head, session.pages) !== golden) fail(`${d}: the pages apart are not the page description (round ${round})`);
        // (the first settings find how much to reserve)
        if (round === 3) { before = session.prepared; memory = session.memory_bytes(); }
        if (round > 3 && session.prepared !== before) fail(`${d}: the stylesheet was read again for setting ${round + 1}`);
        if (round > 3 && session.memory_bytes() > memory) fail(`${d}: the memory grew from ${memory} to ${session.memory_bytes()} bytes`);
      }
      // nothing to type into without the origins
      const typed = await session.type(1, 0, 1, 'x');
      if (typed.status !== 'whole') fail(`${d}: a key without origins answered ${typed.status}`);
      documents++;
      read += session.prepared;
    }
  }
}

// ---- keys ----
// keys.sgml as its elements, in their order, each with the runs of its own
// text (between two child elements, or one and an end of it)
const source = readFileSync(join(resolve(own), 'keys.sgml'), 'utf8');
const MIXED = new Set(['title', 'head', 'p', 'note', 'trim', 'em', 'plain', 'pre', 'c', 'fp']);
function read_document(text) {
  const body = text.indexOf(']>') + 2;
  const parts = [text.slice(0, body)], elements = [], open = [];
  let at = body;
  for (const tag of text.slice(body).matchAll(/<(\/?)([a-z]+)>/g)) {
    const start = body + tag.index, between = text.slice(at, start), top = open[open.length - 1];
    if (top && MIXED.has(top.name)) {
      const run = { text: between, from: top.runs.reduce((n, r) => n + r.text.length, 0) };
      top.runs.push(run);
      parts.push(run);
    } else parts.push(between);
    parts.push(tag[0]);
    if (tag[1]) open.pop();
    else {
      const element = { index: elements.length, name: tag[2], runs: [] };
      elements.push(element);
      open.push(element);
    }
    at = start + tag[0].length;
  }
  parts.push(text.slice(at));
  return { parts, elements };
}
const written = parts => parts.map(p => typeof p === 'string' ? p : p.text).join('');
const LETTERS = 'etaoinshrdlu';
const WORDS = ['and a word more', 'here', 'which is set again', 'x', 'of the page', 'no'];

async function keys(count, more, what) {
  const document = read_document(source);
  if (written(document.parts) !== source) { fail('keys.sgml is not read as it is written'); return null; }
  const work = to_wasi(resolve(own));
  const env = environment({ DAZZLE_FONTS: '', ...more });
  const session_files = disk_files(), plain_files = disk_files();
  const session = new Session(module, { env, cwd: work, files: session_files, reserve: 8 << 20 });
  const engine = new Engine(module, { env, cwd: work, files: plain_files });
  const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'keys.session.json', '-d', 'keys.dsl', 'keys.session.sgml'];
  const lay = () => { const bytes = encoder.encode(written(document.parts)); session_files.write(`${work}/keys.session.sgml`, bytes); plain_files.write(`${work}/keys.session.sgml`, bytes); };
  // the pages a run of the whole document sets, each as its JSON
  const pages_now = async () => {
    const r = await engine.run(['-t', 'canvas', '--origins', '-o', 'keys.plain.json', '-d', 'keys.dsl', 'keys.session.sgml']);
    if (r.status !== 0) { fail(`${what}: a whole run answered ${r.status} ${r.stderr.slice(0, 200)}`); return null; }
    return JSON.parse(plain_files.text(`${work}/keys.plain.json`)).pages.map(p => JSON.stringify(p));
  };
  // the numbers of the pages the session holds otherwise
  const other = async () => {
    const pages = await pages_now();
    if (!pages) return null;
    const held = session.pages.map(bytes => decoder.decode(bytes).replace(/^\{"page":\d+,/, '{'));
    const out = [];
    for (let i = 0; i < Math.max(pages.length, held.length); i++) if (pages[i] !== held[i]) out.push(i + 1);
    return out;
  };
  const set = async () => {
    const r = await session.set(args);
    if (r.status !== 0) fail(`${what}: the document is not set (${r.status} ${r.stderr.slice(0, 200)})`);
    return r;
  };
  let seed = 20261210;
  const draw = below => { seed = (seed * 48271) % 2147483647; return seed % below; };
  lay();
  await set();
  let first = await other();
  if (!first || first.length > 0) { fail(`${what}: the pages apart are not those of a whole run (${first})`); return null; }
  // (what is held against the whole run includes the rules: every page says by which its lines and marks were made)
  for (const bytes of session.pages) {
    const page = JSON.parse(decoder.decode(bytes));
    if (!(page.rules?.length > 0 && page.taken?.length > 0 && page.by?.[0].length === page.lines.length && page.by[1].length === page.marks.length)) { fail(`${what}: a page of the session does not say the rules that made it`); break; }
  }
  const typeable = document.elements.filter(e => e.runs.some(r => r.text.length > 0));
  const done = { keys: 0, kept: 0, whole: 0, pages: 0, title: 0, by: {} };
  for (let k = 0; k < count; k++) {
    // every eighth key in the title, every tenth empties a run or fills an empty one
    const element = k % 8 === 7 ? document.elements[1] : typeable[draw(typeable.length)];
    const full = element.runs.filter(r => r.text.length > 0);
    const empties = k % 10 === 9 || full.length === 0;
    const candidates = empties ? element.runs : full;
    const run = candidates[draw(candidates.length)];
    const was = run.text, at = draw(was.length + 1);
    let next;
    const kind = empties ? (was.length > 0 ? 4 : 5) : draw(4);
    if (kind === 0) next = was.slice(0, at) + LETTERS[draw(LETTERS.length)] + was.slice(at);
    else if (kind === 1) next = was.length > 1 ? was.slice(0, Math.min(at, was.length - 1)) + was.slice(Math.min(at, was.length - 1) + 1) : was + 'e';
    else if (kind === 2) next = was.slice(0, at) + ' ' + WORDS[draw(WORDS.length)] + ' ' + was.slice(at);
    else if (kind === 3) next = was.length > 30 ? was.slice(0, at) + was.slice(Math.min(was.length, at + 1 + draw(25))) : was + ' more';
    else if (kind === 4) next = '';
    else next = 'filled';
    const where = `${what}, key ${k + 1} (${element.name} ${element.index}, own characters ${run.from} to ${run.from + was.length}: ${JSON.stringify(was.slice(0, 30))} -> ${JSON.stringify(next.slice(0, 30))})`;
    const held_before = session.pages.slice();
    const typed = await session.type(element.index, run.from, was.length, next);
    // the document as it is now
    run.text = next;
    let from = 0;
    for (const r of element.runs) { r.from = from; from += r.text.length; }
    lay();
    done.keys++;
    if (typed.status === 'whole') {
      done.whole++;
      if (session.pages.some((bytes, i) => bytes !== held_before[i])) fail(`${where}: not to be had from what is kept, and the pages held changed`);
      // only a run that was empty, or is now, is not to be had
      if (was.length > 0 && next.length > 0) fail(`${where}: not to be had from what is kept`);
      await set();
    } else if (typed.status !== 0) {
      fail(`${where}: answered ${typed.status} ${typed.stderr}`);
      return null;
    } else {
      done.kept++;
      done.pages += typed.changed.length;
      done.by[element.name] = (done.by[element.name] ?? 0) + 1;
      const wrong = await other();
      if (!wrong) return null;
      if (element.index === 1) {
        // the title: the foot of every page is a string made of it
        done.title++;
        if (wrong.length === 0) fail(`${where}: the foot of the pages followed a key in the title`);
        const r = await set();
        if (r.changed.length !== wrong.length) fail(`${where}: ${wrong.length} pages were not what a whole run sets, and the next setting said ${r.changed.length}`);
      } else if (wrong.length > 0) {
        fail(`${where}: pages ${wrong.join(' ')} are not what a whole run sets`);
        await set();
      }
    }
    const still = await other();
    if (still && still.length > 0) { fail(`${where}: after it the pages held are not those of a whole run (${still.join(' ')})`); return null; }
  }
  return { ...done, prepared: session.prepared, pages_held: session.pages.length };
}

// ---- changes ----
// the elements of a text of keys.sgml's shape, in their order: where each
// begins and ends, what it is in, how many elements it is with those in it
function shape_of(text) {
  const body = text.indexOf(']>') + 2, out = [], open = [];
  for (const tag of text.slice(body).matchAll(/<(\/?)([a-z]+)>/g)) {
    const at = body + tag.index;
    if (tag[1]) { const e = open.pop(); e.close = at; e.to = at + tag[0].length; e.size = out.length - e.index; continue; }
    const e = { index: out.length, name: tag[2], parent: open.length ? open[open.length - 1].index : -1, from: at, inside: at + tag[0].length, close: -1, to: -1, size: 1 };
    out.push(e);
    open.push(e);
  }
  return out;
}

// Changes of the document that are more than text, drawn by chance: a
// paragraph split and two made one, a paragraph or a note gone, a note
// come in, a phrase marked and a mark taken off, in a paragraph and in a
// cell, the title another -- in sections.sgml, where the paragraphs are
// in parts and in parts of parts, and the change is said of the part (or
// of the paragraph, for a mark) it is in. Each is set with what the
// engine kept (`change`), and after each a key is typed. Held against a
// run of the whole document every time. `resumed` counts the changes for
// which no rule of an element around the one that changed was evaluated.
const sections = readFileSync(join(resolve(own), 'sections.sgml'), 'utf8');
async function changes(count, more, what) {
  let text = sections;
  const work = to_wasi(resolve(own));
  const env = environment({ DAZZLE_FONTS: '', ...more });
  const session_files = disk_files(), plain_files = disk_files();
  const session = new Session(module, { env, cwd: work, files: session_files, reserve: 8 << 20 });
  const engine = new Engine(module, { env, cwd: work, files: plain_files });
  const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'changes.session.json', '-d', 'keys.dsl', 'changes.session.sgml'];
  const lay = () => { const bytes = encoder.encode(text); session_files.write(`${work}/changes.session.sgml`, bytes); plain_files.write(`${work}/changes.session.sgml`, bytes); };
  const other = async () => {
    const r = await engine.run(['-t', 'canvas', '--origins', '-o', 'changes.plain.json', '-d', 'keys.dsl', 'changes.session.sgml']);
    if (r.status !== 0) { fail(`${what}: a whole run answered ${r.status} ${r.stderr.slice(0, 200)}`); return null; }
    const pages = JSON.parse(plain_files.text(`${work}/changes.plain.json`)).pages.map(p => JSON.stringify(p));
    const held = session.pages.map(bytes => decoder.decode(bytes).replace(/^\{"page":\d+,/, '{'));
    const out = [];
    for (let i = 0; i < Math.max(pages.length, held.length); i++) if (pages[i] !== held[i]) out.push(i + 1);
    return out;
  };
  let seed = 20261211;
  const draw = below => { seed = (seed * 48271) % 2147483647; return seed % below; };
  const pick = list => list[draw(list.length)];
  lay();
  let r = await session.set(args);
  if (r.status !== 0) { fail(`${what}: the document is not set (${r.status} ${r.stderr.slice(0, 200)})`); return null; }
  const done = { changes: 0, exact: 0, numbers: 0, whole: 0, pages: 0, keys: 0, resumed: 0, deep: 0, moved: 0, by: {} };
  for (let k = 0; k < count; k++) {
    const all = shape_of(text);
    const blocks = all.filter(e => e.index > 1 && (e.parent === 0 || all[e.parent].name === 'sec') && e.name !== 'sec' && e.name !== 'head');
    // the text of an element that is its own, as pieces { from, to }
    const own_text = e => { const out = []; let at = e.inside; for (const c of all.filter(c => c.parent === e.index)) { if (c.from > at) out.push({ from: at, to: c.from }); at = c.to; } if (e.close > at) out.push({ from: at, to: e.close }); return out; };
    let name, next, said, numbers = false;
    const op = draw(9);
    if (op === 0) {
      const e = pick(blocks.filter(e => e.name === 'p')), piece = pick(own_text(e).filter(p => p.to - p.from > 4));
      if (!piece) continue;
      const at = piece.from + 1 + draw(piece.to - piece.from - 2);
      name = 'a paragraph split'; next = text.slice(0, at) + '</p>\n<p>' + text.slice(at); said = { parent: e.parent, at: e.index, was: e.size, now: e.size + 1 };
    } else if (op === 1) {
      const pairs = blocks.filter(e => e.name === 'p' && all[e.index + e.size]?.name === 'p' && all[e.index + e.size].parent === e.parent);
      if (pairs.length === 0) continue;
      const e = pick(pairs), second = all[e.index + e.size];
      name = 'two paragraphs made one'; next = text.slice(0, e.close) + ' ' + text.slice(second.inside); said = { parent: e.parent, at: e.index, was: e.size + second.size, now: e.size + second.size - 1 };
    } else if (op === 2) {
      if (blocks.length < 30) continue;
      // (not the one paragraph of a part: a part has one)
      const e = pick(blocks.filter(e => e.name !== 'tbl' && (e.parent === 0 || all.filter(o => o.parent === e.parent).length > 2)));
      numbers = e.name === 'note';
      name = `${e.name === 'note' ? 'a note' : 'a paragraph'} gone`; next = text.slice(0, e.from) + text.slice(e.to); said = { parent: e.parent, at: e.index, was: e.size, now: 0 };
    } else if (op === 3) {
      const e = pick(blocks);
      numbers = true;
      name = 'a note come in'; next = text.slice(0, e.to) + '\n<note>A note <em>come in</em> here, of some words.</note>' + text.slice(e.to); said = { parent: e.parent, at: e.index + e.size, was: 0, now: 2 };
    } else if (op === 4 || op === 5) {
      // (in a paragraph: the paragraph is what changed; in a cell: the cell, in its row)
      const in_cell = op === 5;
      const e = pick(in_cell ? all.filter(e => e.name === 'c') : blocks.filter(e => e.name === 'p' || e.name === 'note')), piece = pick(own_text(e).filter(p => p.to - p.from > 12));
      if (!piece) continue;
      const from = piece.from + 1 + draw(piece.to - piece.from - 10), to = from + 3 + draw(5);
      name = in_cell ? 'a phrase marked in a cell' : 'a phrase marked'; next = text.slice(0, from) + '<em>' + text.slice(from, to) + '</em>' + text.slice(to);
      // (said of what the paragraph is in: the paragraph is another; or of the paragraph: a mark came into it)
      const marks_before = all.filter(c => c.parent === e.index && c.from < from).length;
      said = in_cell || draw(2) === 0 ? { parent: e.parent, at: e.index, was: e.size, now: e.size + 1 } : { parent: e.index, at: e.index + 1 + marks_before, was: 0, now: 1 };
    } else if (op === 6) {
      const marks = all.filter(e => e.name === 'em' && blocks.includes(all[e.parent]));
      if (marks.length === 0) continue;
      const e = pick(marks), above = all[e.parent];
      name = 'a mark taken off'; next = text.slice(0, e.from) + text.slice(e.inside, e.close) + text.slice(e.to);
      said = draw(2) === 0 ? { parent: above.parent, at: above.index, was: above.size, now: above.size - 1 } : { parent: above.index, at: e.index, was: 1, now: 0 };
    } else if (op === 7) {
      const e = all[1];
      name = 'the title another'; next = text.slice(0, e.inside) + pick(WORDS) + ' ' + text.slice(e.inside); said = { parent: 0, at: 1, was: 1, now: 1 };
    } else {
      const e = pick(blocks.filter(e => e.name === 'p'));
      name = 'a paragraph come in'; next = text.slice(0, e.to) + '\n<p>A paragraph that came in, <em>with a phrase</em> and with <plain>text joined</plain> to it.</p>' + text.slice(e.to); said = { parent: e.parent, at: e.index + e.size, was: 0, now: 3 };
    }
    const where = `${what}, change ${k + 1} (${name}: ${JSON.stringify(said)})`;
    text = next;
    lay();
    const changed = await session.change(args, said);
    done.changes++;
    done.by[name] = (done.by[name] ?? 0) + 1;
    if (changed.status === 'whole') {
      done.whole++;
      r = await session.set(args);
      if (r.status !== 0) { fail(`${where}: the document is not set (${r.status} ${r.stderr.slice(0, 200)})`); return null; }
    } else if (changed.status !== 0) {
      fail(`${where}: answered ${changed.status} ${(changed.stderr ?? '').slice(0, 300)}`);
      return null;
    } else {
      done.pages += changed.changed.length;
      // (the document type is in the document here, and is not read again)
      if (changed.declared !== false) fail(`${where}: the document type was read again`);
      // (pages not said whose elements have other indexes now)
      if (changed.shift) done.moved += session.moves.filter(m => m).length;
      if (said.parent !== 0) done.deep++;
      if (changed.resumed && said.parent !== 0) done.resumed++;
      const wrong = await other();
      if (!wrong) return null;
      if (wrong.length === 0) done.exact++;
      else if (numbers) {
        // the numbers of the notes behind it: the next setting says them
        done.numbers++;
        r = await session.set(args);
        if (r.status !== 0 || r.changed.length !== wrong.length) fail(`${where}: ${wrong.length} pages were not what a whole run sets, and the next setting said ${r.changed.length} (${r.status})`);
      } else {
        fail(`${where}: pages ${wrong.join(' ')} are not what a whole run sets`);
        r = await session.set(args);
      }
    }
    // ... and a key behind it, set from what is kept now
    const document = read_document(text);
    const typeable = document.elements.filter(e => e.index !== 1 && e.runs.some(r => r.text.length > 3));
    const element = pick(typeable), run = pick(element.runs.filter(r => r.text.length > 3));
    const at = 1 + draw(run.text.length - 2), was = run.text;
    run.text = was.slice(0, at) + pick(LETTERS.split('')) + was.slice(at);
    const typed = await session.type(element.index, run.from, was.length, run.text);
    text = written(document.parts);
    lay();
    if (typed.status === 'whole') {
      r = await session.set(args);
      if (r.status !== 0) { fail(`${where}: the document is not set behind a key (${r.status})`); return null; }
    } else if (typed.status !== 0) {
      fail(`${where}: a key behind it (${element.name} ${element.index}) answered ${typed.status} ${typed.stderr}`);
      return null;
    } else {
      done.keys++;
      const wrong = await other();
      if (!wrong) return null;
      if (wrong.length > 0) { fail(`${where}: a key behind it (${element.name} ${element.index}, own characters ${run.from} to ${run.from + was.length}): pages ${wrong.join(' ')} are not what a whole run sets`); r = await session.set(args); }
    }
    const still = await other();
    if (still && still.length > 0) { fail(`${where}: after it the pages held are not those of a whole run (${still.join(' ')})`); return null; }
  }
  return { ...done, prepared: session.prepared, memory: session.memory_bytes() };
}

// ---- footnotes ----
// Keys and changes drawn by chance in footnotes.sgml, where paragraphs and
// cells call footnotes that stand at the foot of the pages: each set from
// or with what the engine kept, and held against a run of the whole
// document. A footnote is called by a star there, so that nothing counts
// on behind one that comes or goes: the pages are those of the whole run,
// every time.
const noted = readFileSync(join(resolve(own), 'footnotes.sgml'), 'utf8');
async function footnotes(count, more, what) {
  let text = noted;
  const work = to_wasi(resolve(own));
  const env = environment({ DAZZLE_FONTS: '', ...more });
  const session_files = disk_files(), plain_files = disk_files();
  const session = new Session(module, { env, cwd: work, files: session_files, reserve: 8 << 20 });
  const engine = new Engine(module, { env, cwd: work, files: plain_files });
  const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'footnotes.session.json', '-d', 'footnotes.dsl', 'footnotes.session.sgml'];
  const lay = () => { const bytes = encoder.encode(text); session_files.write(`${work}/footnotes.session.sgml`, bytes); plain_files.write(`${work}/footnotes.session.sgml`, bytes); };
  // the pages a whole run sets, and which of those the session holds are others
  let whole_pages = [];
  const other = async () => {
    const r = await engine.run(['-t', 'canvas', '--origins', '-o', 'footnotes.plain.json', '-d', 'footnotes.dsl', 'footnotes.session.sgml']);
    if (r.status !== 0) { fail(`${what}: a whole run answered ${r.status} ${r.stderr.slice(0, 200)}`); return null; }
    whole_pages = JSON.parse(plain_files.text(`${work}/footnotes.plain.json`)).pages;
    const pages = whole_pages.map(p => JSON.stringify(p));
    const held = session.pages.map(bytes => decoder.decode(bytes).replace(/^\{"page":\d+,/, '{'));
    const out = [];
    for (let i = 0; i < Math.max(pages.length, held.length); i++) if (pages[i] !== held[i]) out.push(i + 1);
    return out;
  };
  // where the footnotes stand: for each that has a part, the page of its first
  const standing = () => {
    const at = new Map();
    let parts = 0, parted = 0;
    whole_pages.forEach((page, p) => {
      for (const [element] of page.notes ?? []) { parts++; if (at.has(element)) parted++; else at.set(element, p); }
    });
    return { at, parts, parted };
  };
  let seed = 20261224;
  const draw = below => { seed = (seed * 48271) % 2147483647; return seed % below; };
  const pick = list => list[draw(list.length)];
  lay();
  let r = await session.set(args);
  if (r.status !== 0) { fail(`${what}: the document is not set (${r.status} ${r.stderr.slice(0, 200)})`); return null; }
  const first = await other();
  if (!first || first.length > 0) { fail(`${what}: the pages apart are not those of a whole run (${first})`); return null; }
  let stood = standing();
  if (stood.parts === 0 || stood.parted === 0) { fail(`${what}: ${stood.parts} parts of footnotes at the foot of the pages, ${stood.parted} footnotes parted`); return null; }
  const done = { steps: 0, keys: 0, in_note: 0, changes: 0, whole: 0, pages: 0, moved: 0, parted: stood.parted, most: stood.parts, by: {} };
  for (let k = 0; k < count; k++) {
    const all = shape_of(text);
    const own_text = e => { const out = []; let at = e.inside; for (const c of all.filter(c => c.parent === e.index)) { if (c.from > at) out.push({ from: at, to: c.from }); at = c.to; } if (e.close > at) out.push({ from: at, to: e.close }); return out; };
    const calls = all.filter(e => e.name === 'fn'), paragraphs = all.filter(e => e.name === 'p');
    const op = draw(12);
    let name, said = null, typed = null, next = text;
    if (op < 6) {
      // a key: in a footnote, in what calls one, or anywhere; or words
      // put into one of the first paragraphs, or taken out of it
      const document = read_document(text);
      const with_text = document.elements.filter(e => e.index !== 1 && e.runs.some(run => run.text.length > 3));
      let from = with_text;
      if (op === 0 || op === 1) from = with_text.filter(e => e.name === 'fp' || (e.name === 'em' && all[all[e.index].parent].name === 'fp'));
      else if (op === 2) from = with_text.filter(e => calls.some(c => c.parent === e.index));
      else if (op === 3 || op === 4) from = with_text.filter(e => e.name === 'p').slice(0, 8);
      const element = pick(from), run = pick(element.runs.filter(run => run.text.length > 3));
      const at = 1 + draw(run.text.length - 2), was = run.text;
      if (op === 3) { name = 'words put in before footnotes'; run.text = was.slice(0, at) + ' ' + Array.from({ length: 6 + draw(10) }, () => pick(WORDS)).join(' ') + ' ' + was.slice(at); }
      else if (op === 4) { name = 'words taken out before footnotes'; run.text = was.length > 60 ? was.slice(0, at) + was.slice(Math.min(was.length - 1, at + 40 + draw(120))) : was + ' more'; }
      else { name = op < 2 ? 'a key in a footnote' : op === 2 ? 'a key in what calls a footnote' : 'a key'; run.text = draw(3) === 0 && was.length > 5 ? was.slice(0, at) + was.slice(at + 1) : was.slice(0, at) + pick(LETTERS.split('')) + was.slice(at); }
      typed = { element: element.index, from: run.from, count: was.length, text: run.text };
      next = written(document.parts);
    } else if (op === 6 || op === 7) {
      // a footnote comes into a paragraph or a cell, said of that
      const e = pick(all.filter(e => e.name === 'p' || e.name === 'c')), piece = pick(own_text(e).filter(p => p.to - p.from > 8));
      if (!piece) continue;
      let at = piece.from + 2 + draw(piece.to - piece.from - 4);
      while (at < piece.to - 1 && text[at] !== ' ') at++;
      name = `a footnote come into a ${e.name === 'c' ? 'cell' : 'paragraph'}`;
      next = text.slice(0, at) + '<fn><fp>A footnote that came in, <em>with a phrase</em> and some words more.</fp></fn>' + text.slice(at);
      // (in a cell: the cell is another, in its row)
      const before = all.filter(c => c.index > e.index && c.from < at).length;
      said = e.name === 'c' ? { parent: e.parent, at: e.index, was: e.size, now: e.size + 3 } : { parent: e.index, at: e.index + 1 + before, was: 0, now: 3 };
    } else if (op === 8) {
      if (calls.length < 6) continue;
      const e = pick(calls.filter(c => all[c.parent].name === 'p'));
      name = 'a footnote gone'; next = text.slice(0, e.from) + text.slice(e.to); said = { parent: e.parent, at: e.index, was: e.size, now: 0 };
    } else if (op === 9) {
      const e = pick(paragraphs), piece = pick(own_text(e).filter(p => p.to - p.from > 4));
      if (!piece) continue;
      const at = piece.from + 1 + draw(piece.to - piece.from - 2);
      name = 'a paragraph split'; next = text.slice(0, at) + '</p>\n<p>' + text.slice(at); said = { parent: e.parent, at: e.index, was: e.size, now: e.size + 1 };
    } else if (op === 10) {
      const pairs = paragraphs.filter(e => all[e.index + e.size]?.name === 'p');
      if (pairs.length === 0 || paragraphs.length < 12) continue;
      const e = pick(pairs), second = all[e.index + e.size];
      name = 'two paragraphs made one'; next = text.slice(0, e.close) + ' ' + text.slice(second.inside); said = { parent: e.parent, at: e.index, was: e.size + second.size, now: e.size + second.size - 1 };
    } else {
      // a phrase marked in a footnote: said of its paragraph there, or of the footnote
      const e = pick(all.filter(e => e.name === 'fp')), piece = pick(own_text(e).filter(p => p.to - p.from > 12));
      if (!piece) continue;
      const from = piece.from + 1 + draw(piece.to - piece.from - 10), to = from + 3 + draw(5);
      name = 'a phrase marked in a footnote'; next = text.slice(0, from) + '<em>' + text.slice(from, to) + '</em>' + text.slice(to);
      const marks_before = all.filter(c => c.parent === e.index && c.from < from).length;
      said = draw(2) === 0 ? { parent: e.parent, at: e.index, was: e.size, now: e.size + 1 } : { parent: e.index, at: e.index + 1 + marks_before, was: 0, now: 1 };
    }
    const where = `${what}, step ${k + 1} (${name}: ${JSON.stringify(said ?? { element: typed.element, from: typed.from, count: typed.count })})`;
    text = next;
    lay();
    const set = typed ? await session.type(typed.element, typed.from, typed.count, typed.text) : await session.change(args, said);
    done.steps++;
    done.by[name] = (done.by[name] ?? 0) + 1;
    if (set.status === 'whole') {
      // (a key is always to be had here: no run is emptied or filled)
      if (typed) fail(`${where}: not to be had from what is kept`);
      done.whole++;
      r = await session.set(args);
      if (r.status !== 0) { fail(`${where}: the document is not set (${r.status} ${r.stderr.slice(0, 200)})`); return null; }
    } else if (set.status !== 0) {
      fail(`${where}: answered ${set.status} ${(set.stderr ?? '').slice(0, 300)}`);
      return null;
    } else {
      done.pages += set.changed.length;
      if (typed) done.keys++; else done.changes++;
      if (name === 'a key in a footnote') done.in_note++;
    }
    const wrong = await other();
    if (!wrong) return null;
    if (wrong.length > 0) { fail(`${where}: pages ${wrong.join(' ')} are not what a whole run sets`); return null; }
    // how the footnotes stand now: one that was there and is on another page went with its line
    const now = standing();
    if (typed) for (const [element, page] of now.at) if (stood.at.has(element) && stood.at.get(element) !== page) done.moved++;
    done.parted = Math.max(done.parted, now.parted);
    done.most = Math.max(done.most, now.parts);
    stood = now;
  }
  return { ...done, pages_held: session.pages.length };
}

// ---- a sequence in which no line ends ----
// bound.sgml of the pdf suite: words typed before a sequence that says
// inhibit-line-breaks?, one after the other, so that it comes to the end
// of its line, goes to the next whole and on; and characters typed INTO
// one until it is wider than its line and is broken. After every key the
// pages held are those of a whole run.
async function bound(what) {
  const text = readFileSync(join(resolve(fixtures), 'bound.sgml'), 'utf8');
  const work = to_wasi(resolve(fixtures));
  const env = environment({ DAZZLE_FONTS: '', DAZZLE_HYPHENATION: 'patterns' });
  const session_files = disk_files(), plain_files = disk_files();
  const session = new Session(module, { env, cwd: work, files: session_files, reserve: 8 << 20 });
  const engine = new Engine(module, { env, cwd: work, files: plain_files });
  const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'bound.session.json', '-d', 'bound.dsl', 'bound.session.sgml'];
  // the second paragraph and the first sequence in it, as the document's
  // elements are counted: doc, h, p with three, h, p
  const before = '<p>The book is set as a file for a printer with <held>', paragraph = 7, held = 8;
  const at = text.indexOf(before);
  if (at < 0 || text.indexOf('<held>') !== at + before.length - 6) { fail(`${what}: bound.sgml is not the document this part was written for`); return null; }
  let own = 'The book is set as a file for a printer with ', name = '-t pdf';
  const rest = text.slice(at + before.length + name.length);
  const lay = () => { const bytes = encoder.encode(text.slice(0, at) + '<p>' + own + '<held>' + name + rest); session_files.write(`${work}/bound.session.sgml`, bytes); plain_files.write(`${work}/bound.session.sgml`, bytes); };
  const other = async () => {
    const r = await engine.run(['-t', 'canvas', '--origins', '-o', 'bound.plain.json', '-d', 'bound.dsl', 'bound.session.sgml']);
    if (r.status !== 0) { fail(`${what}: a whole run answered ${r.status} ${r.stderr.slice(0, 200)}`); return null; }
    const pages = JSON.parse(plain_files.text(`${work}/bound.plain.json`)).pages.map(p => JSON.stringify(p));
    const kept = session.pages.map(bytes => decoder.decode(bytes).replace(/^\{"page":\d+,/, '{'));
    const out = [];
    for (let i = 0; i < Math.max(pages.length, kept.length); i++) if (pages[i] !== kept[i]) out.push(i + 1);
    return out;
  };
  lay();
  const first = await session.set(args);
  if (first.status !== 0) { fail(`${what}: the document is not set (${first.status} ${first.stderr.slice(0, 200)})`); return null; }
  const begun = await other();
  if (!begun || begun.length > 0) { fail(`${what}: the pages apart are not those of a whole run (${begun})`); return null; }
  const done = { keys: 0, kept: 0 };
  const key = async (element, from, count, put, where) => {
    const typed = await session.type(element, from, count, put);
    lay();
    done.keys++;
    if (typed.status === 'whole') { const r = await session.set(args); if (r.status !== 0) { fail(`${where}: the document is not set`); return false; } }
    else if (typed.status !== 0) { fail(`${where}: answered ${typed.status} ${typed.stderr}`); return false; }
    else done.kept++;
    const wrong = await other();
    if (!wrong) return false;
    if (wrong.length > 0) { fail(`${where}: pages ${wrong.join(' ')} are not what a whole run sets`); return false; }
    return true;
  };
  // before it: twelve characters, one by one, then taken out again
  // (a key is the run of the element's own text it is in, as it is now)
  for (let k = 0; k < 12; k++) {
    const was = own.length;
    own = own.slice(0, 4) + 'emo'[k % 3] + own.slice(4);
    if (!await key(paragraph, 0, was, own, `${what}, character ${k + 1} before the sequence`)) return null;
  }
  for (let k = 0; k < 12; k++) {
    const was = own.length;
    own = own.slice(0, 4) + own.slice(5);
    if (!await key(paragraph, 0, was, own, `${what}, character ${k + 1} before the sequence taken out`)) return null;
  }
  // in it: words, until it is wider than its line
  for (let k = 0; k < 9; k++) {
    const word = [' -o', ' a.pdf', ' -d', ' a.dsl', ' -V', ' draft', ' -c', ' cat', ' x'][k];
    const was = name.length;
    name += word;
    if (!await key(held, 0, was, name, `${what}, word ${k + 1} in the sequence`)) return null;
  }
  if (done.kept < done.keys - 2) fail(`${what}: ${done.kept} of ${done.keys} keys were set from what was kept`);
  return done;
}

// ---- the numbers of elements where a change processes them ----
// numbers.sgml with numbers.dsl: every paragraph says its number among
// the paragraphs of the document, among those of its part, and by part
// and paragraph. Each change is in the LAST part and reaches to its end,
// so that every element whose number it changes is processed -- one the
// engine is not told of keeps the number it had, by design.
async function numbered(what) {
  const head = readFileSync(join(resolve(own), 'numbers.sgml'), 'utf8');
  const cut = head.indexOf('<doc>');
  if (cut < 0) { fail(`${what}: numbers.sgml is not the document this part was written for`); return null; }
  const work = to_wasi(resolve(own));
  const env = environment({ DAZZLE_FONTS: '' });
  const session_files = disk_files(), plain_files = disk_files();
  const session = new Session(module, { env, cwd: work, files: session_files, reserve: 8 << 20 });
  const engine = new Engine(module, { env, cwd: work, files: plain_files });
  const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'numbers.session.json', '-d', 'numbers.dsl', 'numbers.session.sgml'];
  const first = '<sec><p>one</p><p>two</p></sec>';
  // doc 0, sec 1, p 2, p 3, sec 4, and what the second part holds from 5 on
  const steps = [
    ['<p>three</p><p>four</p><p>five</p>', null],
    ['<p>THREE</p><p>four</p><p>five</p>', { parent: 4, at: 5, was: 1, now: 1 }],
    ['<q>other</q><p>four</p><p>five</p>', { parent: 4, at: 5, was: 3, now: 3 }],
    ['<p>new</p><q>other</q><p>four</p><p>five</p>', { parent: 4, at: 5, was: 3, now: 4 }],
    ['<p>newer</p><q>other</q><p>four</p><p>five</p>', { parent: 4, at: 5, was: 1, now: 1 }],
    ['<p>four</p><p>five</p>', { parent: 4, at: 5, was: 4, now: 2 }],
    ['<p>four</p><q>last</q><p>five</p><p>six</p>', { parent: 4, at: 6, was: 1, now: 3 }],
  ];
  const texts = pages => pages.map(page => JSON.parse(page).ops.filter(op => op[0] === 'text').map(op => op[6]).join('')).join(' / ');
  const done = { changes: 0, kept: 0 };
  for (const [second, said] of steps) {
    const bytes = encoder.encode(head.slice(0, cut) + '<doc>' + first + '<sec>' + second + '</sec></doc>\n');
    session_files.write(`${work}/numbers.session.sgml`, bytes);
    plain_files.write(`${work}/numbers.session.sgml`, bytes);
    const where = `${what}, ${said ? 'the change to' : 'the setting of'} ${second}`;
    const answer = said ? await session.change(args, said) : await session.set(args);
    if (answer.status !== 0) { fail(`${where}: answered ${answer.status} ${String(answer.stderr).slice(0, 200)}`); return null; }
    if (said) { done.changes++; if (!answer.whole) done.kept++; }
    const r = await engine.run(['-t', 'canvas', '--origins', '-o', 'numbers.plain.json', '-d', 'numbers.dsl', 'numbers.session.sgml']);
    if (r.status !== 0) { fail(`${where}: a whole run answered ${r.status} ${r.stderr.slice(0, 200)}`); return null; }
    const pages = JSON.parse(plain_files.text(`${work}/numbers.plain.json`)).pages.map(p => JSON.stringify(p));
    const held = session.pages.map(page => decoder.decode(page).replace(/^\{"page":\d+,/, '{'));
    if (pages.length !== held.length || pages.some((page, i) => page !== held[i])) { fail(`${where}: the pages say "${texts(held)}" and a whole run sets "${texts(pages)}"`); return null; }
  }
  if (done.kept !== done.changes) fail(`${what}: ${done.kept} of ${done.changes} changes were set with what was kept`);
  return done;
}

// ---- one instance, two output types ----
// A run after a run of another output type, in ONE instance of the
// library: what it writes is what the same run writes in an instance of
// its own. (The classes of the transformation are bound by a switch of
// the process; a run of pages switched it off, and nothing on again.)
async function two_types(what) {
  const work = to_wasi(resolve(own));
  const env = environment({ DAZZLE_FONTS: '' });
  const runs = [
    ['-t', 'sgml', '-o', 'types.out', '-d', 'types.dsl', 'numbers.sgml'],
    ['-t', 'canvas', '-o', 'types.out', '-d', 'numbers.dsl', 'numbers.sgml'],
    ['-t', 'sgml', '-o', 'types.out', '-d', 'types.dsl', 'numbers.sgml'],
    ['-t', 'fot', '-o', 'types.out', '-d', 'types.dsl', 'numbers.sgml'],
    ['-t', 'xml', '-o', 'types.out', '-d', 'types.dsl', 'numbers.sgml'],
    ['-t', 'canvas', '-o', 'types.out', '-d', 'numbers.dsl', 'numbers.sgml'],
    ['-t', 'sgml-html', '-o', 'types.out', '-d', 'types.dsl', 'numbers.sgml'],
  ];
  const files = disk_files();
  const one = new Engine(module, { env, cwd: work, files });
  let n = 0;
  for (const args of runs) {
    const own_files = disk_files();
    const alone = await new Engine(module, { env, cwd: work, files: own_files }).run(args);
    const after = await one.run(args);
    n++;
    const where = `${what}, run ${n} (${args.slice(0, 2).join(' ')})`;
    if (alone.status !== 0) { fail(`${where}: an instance of its own answered ${alone.status} ${alone.stderr.slice(0, 200)}`); return null; }
    if (after.status !== alone.status || after.stderr !== alone.stderr) { fail(`${where}: answered ${after.status} ${after.stderr.slice(0, 200)}`); return null; }
    const wrote = files.text(`${work}/types.out`), wanted = own_files.text(`${work}/types.out`);
    if (!wanted || wanted.length < 40) { fail(`${where}: an instance of its own wrote nothing to compare with`); return null; }
    if (wrote !== wanted) { fail(`${where}: wrote ${JSON.stringify(wrote.slice(0, 80))} where an instance of its own writes ${JSON.stringify(wanted.slice(0, 80))}`); return null; }
  }
  if (one.instances !== 1) { fail(`${what}: the runs took ${one.instances} instances`); return null; }
  return { runs: n };
}

// ---- a stylesheet for which no builder is kept ----
// indirect.dsl has an indirect sosofo in the head of its pages: the
// document is run a second time when the pages are known, and the
// session keeps no builder. A key and a change are answered 'whole' and
// change nothing; the setting behind each says no page.
async function unkept(what) {
  const text = readFileSync(join(resolve(own), 'numbers.sgml'), 'utf8');
  const work = to_wasi(resolve(own));
  const env = environment({ DAZZLE_FONTS: '' });
  const files = disk_files();
  const session = new Session(module, { env, cwd: work, files, reserve: 8 << 20 });
  const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'indirect.session.json', '-d', 'indirect.dsl', 'indirect.session.sgml'];
  files.write(`${work}/indirect.session.sgml`, encoder.encode(text));
  const first = await session.set(args);
  if (first.status !== 0 || first.count !== 2) { fail(`${what}: the document is not set in two pages (${first.status}, ${first.count} pages, ${String(first.stderr).slice(0, 200)})`); return null; }
  const said = JSON.parse(decoder.decode(session.pages[1])).ops.filter(op => op[0] === 'text').map(op => op[6]).join('');
  if (!said.startsWith('page2of2')) { fail(`${what}: the second page does not begin with "page 2 of 2" (${said})`); return null; }
  const before = session.pages.map(page => decoder.decode(page));
  // the first paragraph: doc 0, sec 1, p 2
  const typed = await session.type(2, 0, 3, 'once');
  if (typed.status !== 'whole') { fail(`${what}: a key was answered ${JSON.stringify(typed.status)} ${String(typed.stderr).slice(0, 200)}, not 'whole'`); return null; }
  if (session.pages.some((page, i) => decoder.decode(page) !== before[i])) { fail(`${what}: a key that was not set changed the pages held`); return null; }
  const again = await session.set(args);
  if (again.status !== 0 || again.changed.length !== 0) { fail(`${what}: the setting behind the key answered ${again.status} and said ${again.changed.length} pages of a document that is the same`); return null; }
  const changed = await session.change(args, { parent: 1, at: 2, was: 1, now: 1 });
  if (changed.status !== 'whole') { fail(`${what}: a change was answered ${JSON.stringify(changed.status)}, not 'whole'`); return null; }
  files.write(`${work}/indirect.session.sgml`, encoder.encode(text.replace('<p>one</p>', '<p>once</p>')));
  const last = await session.set(args);
  if (last.status !== 0 || last.changed.length !== 1 || last.changed[0][0] !== 0) { fail(`${what}: the setting of the document changed answered ${last.status} and said the pages ${last.changed.map(([number]) => number + 1).join(' ')}`); return null; }
  return { keys: 1, changes: 1 };
}

// ---- what a run in pieces says of a mistake ----
// The pieces of a session's run say what a whole run says, on the message
// stream: no specification named (the piece that prepares printed a line
// of its own on the standard output), and a file of --locations that
// cannot be written -- which a whole run meets before the document is
// read and a piece when the pages are set (it named the page
// description's file).
async function mistaken(what) {
  const text = readFileSync(join(resolve(own), 'numbers.sgml'), 'utf8');
  const work = to_wasi(resolve(own));
  const env = environment({ DAZZLE_FONTS: '' });
  const files = disk_files();
  files.write(`${work}/mistaken.session.sgml`, encoder.encode(text));
  const session = new Session(module, { env, cwd: work, files, reserve: 8 << 20 });
  const bare = await session.set(['-t', 'canvas', '--origins', '--apart', '-o', 'mistaken.session.json', 'mistaken.session.sgml']);
  if (bare.status !== 1 || bare.stdout !== '' || !/:E: no DSSSL specification: use -d to specify\n$/.test(bare.stderr))
    { fail(`${what}: without -d the session answered ${bare.status}, ${JSON.stringify(bare.stdout)} on the standard output and ${JSON.stringify(bare.stderr)}`); return null; }
  const nowhere = await session.set(['-t', 'canvas', '--origins', '--apart', '-o', 'mistaken.session.json', '--locations', 'no-such-directory/places.json', '-d', 'numbers.dsl', 'mistaken.session.sgml']);
  if (nowhere.status !== 1 || !/:E: cannot open output file "no-such-directory\/places\.json" \(/.test(nowhere.stderr) || nowhere.stderr.includes('mistaken.session.json'))
    { fail(`${what}: with a file of --locations that cannot be written the session answered ${nowhere.status} and ${JSON.stringify(nowhere.stderr)}`); return null; }
  // ... and the session is good for a setting behind both
  const good = await session.set(['-t', 'canvas', '--origins', '--apart', '-o', 'mistaken.session.json', '-d', 'numbers.dsl', 'mistaken.session.sgml']);
  if (good.status !== 0 || good.count !== 1) { fail(`${what}: the setting behind the two mistakes answered ${good.status}`); return null; }
  return { said: 2 };
}

// ---- the memory over many changes ----
// sections.sgml with its document type in a file beside it, and in that
// file 2000 elements more, none of them in the document: reading such a
// document type is most of what a setting of a small document takes, in
// time and in memory (DocBook's is of that kind). `rounds` times a
// paragraph is split and the two made one again, each set with what the
// engine kept; the changes may leave `most` bytes behind, and `room` of
// that is reserved for them beforehand.
async function long(rounds, most, room, what) {
  const head = sections.slice(0, sections.indexOf(']>') + 2), body = sections.slice(head.length);
  const names = Array.from({ length: 2000 }, (_, i) => `f${i}`);
  const dtd = head.slice(head.indexOf('[') + 1, head.lastIndexOf(']'))
    + names.map((n, i) => `<!ELEMENT ${n} - - (#PCDATA|${Array.from({ length: 30 }, (_, j) => names[(i + 1 + j * 61) % names.length]).join('|')})*>\n`).join('');
  let text = '<!DOCTYPE doc SYSTEM "long.session.dtd">' + body;
  const work = to_wasi(resolve(own));
  const env = environment({ DAZZLE_FONTS: '' });
  const session_files = disk_files(), plain_files = disk_files();
  for (const files of [session_files, plain_files]) files.write(`${work}/long.session.dtd`, encoder.encode(dtd));
  const session = new Session(module, { env, cwd: work, files: session_files, reserve: 8 << 20, room });
  const engine = new Engine(module, { env, cwd: work, files: plain_files });
  const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'long.session.json', '-d', 'keys.dsl', 'long.session.sgml'];
  const lay = () => { const bytes = encoder.encode(text); session_files.write(`${work}/long.session.sgml`, bytes); plain_files.write(`${work}/long.session.sgml`, bytes); };
  const other = async () => {
    const r = await engine.run(['-t', 'canvas', '--origins', '-o', 'long.plain.json', '-d', 'keys.dsl', 'long.session.sgml']);
    if (r.status !== 0) { fail(`${what}: a whole run answered ${r.status} ${r.stderr.slice(0, 200)}`); return -1; }
    const pages = JSON.parse(plain_files.text(`${work}/long.plain.json`)).pages.map(p => JSON.stringify(p));
    const held = session.pages.map(bytes => decoder.decode(bytes).replace(/^\{"page":\d+,/, '{'));
    let wrong = 0;
    for (let i = 0; i < Math.max(pages.length, held.length); i++) if (pages[i] !== held[i]) wrong++;
    return wrong;
  };
  lay();
  // (the first settings find how much to reserve)
  let r;
  for (let i = 0; i < 3; i++) {
    r = await session.set(args);
    if (r.status !== 0) { fail(`${what}: the document is not set (${r.status} ${r.stderr.slice(0, 200)})`); return null; }
  }
  // (what a setting leaves in the memory -- the document type among it -- as the session knows it)
  const setting = session.memory_bytes(), took = session.set_top - session.end, reserve = session.reserve;
  const done = { changes: 0, whole: 0, taken: 0, left: 0, most_left: 0, memory: setting, instances: session.prepared, setting, took };
  const before = session.prepared;
  let split = -1;
  for (let k = 0; k < rounds * 2; k++) {
    const all = shape_of(text);
    let said;
    if (k % 2 === 0) {
      // (the paragraph the round is in: every seventh of the document's)
      const paragraphs = all.filter(e => e.name === 'p' && e.close - e.inside > 40 && !text.slice(e.inside, e.close).includes('<'));
      const e = paragraphs[(k / 2 * 7) % paragraphs.length], at = e.inside + 20;
      text = text.slice(0, at) + '</p>\n<p>' + text.slice(at);
      said = { parent: e.parent, at: e.index, was: e.size, now: e.size + 1 };
      split = e.index;
    } else {
      const e = all[split], second = all[e.index + e.size];
      text = text.slice(0, e.close) + text.slice(second.inside);
      said = { parent: e.parent, at: e.index, was: e.size + second.size, now: e.size + second.size - 1 };
    }
    lay();
    const where = `${what}, change ${k + 1}`;
    const held = session.left_behind();
    const changed = await session.change(args, said, { most });
    done.changes++;
    if (changed.status !== 0) {
      // (also 'whole': where the changes have left what they may, the
      // session sets the document whole by itself and answers as for a
      // change)
      fail(`${where}: answered ${changed.status} ${(changed.stderr ?? '').slice(0, 300)}`);
      return null;
    } else if (changed.whole) done.whole++;
    else {
      if (changed.declared === false) done.taken++;
      const left = session.left_behind() - held;
      done.left += left;
      done.most_left = Math.max(done.most_left, left);
    }
    done.memory = Math.max(done.memory, session.memory_bytes());
    if (k % 100 === 99 || k === rounds * 2 - 1) {
      const wrong = await other();
      if (wrong !== 0) { fail(`${where}: ${wrong} pages are not what a whole run sets`); return null; }
    }
  }
  if (text !== '<!DOCTYPE doc SYSTEM "long.session.dtd">' + body) fail(`${what}: the document is not what it was after ${rounds} rounds`);
  const set_with_kept = done.changes - done.whole;
  if (done.taken !== set_with_kept) fail(`${what}: ${set_with_kept} changes were set with what was kept, and ${done.taken} of them took the document type of the run before`);
  if (!(done.left / Math.max(1, set_with_kept) <= took / 4)) fail(`${what}: a change left ${Math.round(done.left / Math.max(1, set_with_kept))} bytes behind, a setting takes ${took}`);
  if (session.reserve !== reserve) fail(`${what}: ${reserve} bytes were reserved for a setting, and ${session.reserve} after the changes`);
  if (done.whole < 3) fail(`${what}: the session set the document whole ${done.whole} times in ${done.changes} changes -- too few to say anything of the memory`);
  if (session.anew !== done.whole) fail(`${what}: ${done.whole} changes were answered by the document set whole, and the session counts ${session.anew}`);
  if (room > 0) {
    if (session.roomy !== room) fail(`${what}: ${session.roomy} of ${room} bytes were reserved for what the changes leave`);
    if (done.memory !== setting) fail(`${what}: the memory grew from ${setting} to ${done.memory} bytes with room for what the changes leave`);
    if (session.prepared !== before) fail(`${what}: the stylesheet was read ${session.prepared - before} times for the ${done.whole} settings the session made by itself`);
  } else {
    // (and the megabyte the session asks the allocator for, to know where the memory in use ends)
    if (done.memory > setting + most + done.most_left + (1 << 20)) fail(`${what}: the memory grew to ${done.memory} bytes -- a setting takes ${setting}, the changes may leave ${most}, one left ${done.most_left} at most`);
    if (session.prepared - before !== done.whole) fail(`${what}: the session set the document whole ${done.whole} times and read the stylesheet ${session.prepared - before} times`);
  }
  return { ...done, instances: session.prepared - before };
}

const count = Number(keys_arg);
const plain = await keys(count, {}, 'keys');
const poisoned = plain ? await keys(Math.min(count, 40), { SCALY_POISON: '1' }, 'keys with released pages overwritten') : null;
const changed = poisoned ? await changes(Math.max(40, Math.floor(count * 0.8)), {}, 'changes') : null;
const changed_poisoned = changed ? await changes(Math.min(count, 30), { SCALY_POISON: '1' }, 'changes with released pages overwritten') : null;
const foot = changed_poisoned ? await footnotes(Math.max(60, Math.floor(count * 0.8)), {}, 'footnotes') : null;
const foot_poisoned = foot ? await footnotes(Math.min(count, 30), { SCALY_POISON: '1' }, 'footnotes with released pages overwritten') : null;
const held_line = foot_poisoned ? await bound('a sequence in which no line ends') : null;
const counted = held_line ? await numbered('numbers') : null;
const typed_twice = counted ? await two_types('two output types in one instance') : null;
const not_kept = typed_twice ? await unkept('a stylesheet with an indirect sosofo') : null;
const told = not_kept ? await mistaken('a mistake said by a run in pieces') : null;
const lasting = told ? await long(Math.max(20, count >> 1), 32 << 20, 32 << 20, 'many changes') : null;
const growing = lasting ? await long(Math.max(20, count >> 1), 32 << 20, 0, 'many changes without room for what they leave') : null;

if (changed && changed.moved === 0) fail('changes: no page was left unsaid for the indexes of its elements alone');
if (changed && changed.resumed !== changed.deep) fail(`changes: ${changed.deep} were in a part, and ${changed.resumed} of them were set without the rules of what the part is in`);
if (foot && (foot.moved === 0 || foot.in_note === 0 || foot.changes === 0)) fail(`footnotes: ${foot.moved} footnotes went to another page with a key, ${foot.in_note} keys in a footnote and ${foot.changes} changes were set from what was kept`);
if (failures.length > 0 || !plain || !poisoned || !changed || !changed_poisoned || !foot || !foot_poisoned || !held_line || !counted || !typed_twice || !not_kept || !told || !lasting || !growing) {
  for (const f of failures) console.log('dazzle (session): FAIL ' + f);
  process.exit(1);
}
console.log(`dazzle (session): PASS (${documents} documents set ${settings} times, their pages apart the page descriptions, the stylesheet read ${read} times; ${plain.keys} keys in a document of ${plain.pages_held} pages: ${plain.kept} set from what was kept -- ${Object.entries(plain.by).map(([name, n]) => `${n} in ${name}`).join(', ')} --, ${(plain.pages / plain.kept).toFixed(1)} pages other a key, each time the pages a whole run sets but for the string made of the title (${plain.title} keys), ${plain.whole} not to be had and set whole; ${poisoned.keys} more with released pages overwritten; ${changed.changes} changes that are more than text -- ${Object.entries(changed.by).map(([name, n]) => `${n} ${name}`).join(', ')} --, each set with what was kept: ${changed.exact} times the pages a whole run sets, ${changed.numbers} times but for the numbers of the notes behind a note that came or went, ${changed.whole} set whole, ${changed.resumed} of the ${changed.deep} in a part without a rule of what that part is in evaluated, ${(changed.pages / Math.max(1, changed.changes - changed.whole)).toFixed(1)} pages said a change and ${(changed.moved / Math.max(1, changed.changes - changed.whole)).toFixed(1)} not said where elements came or went -- moved by the session, and ${changed.keys} keys behind them from what was kept then; ${changed_poisoned.changes} more with released pages overwritten; ${foot.steps} keys and changes in a document with footnotes at the foot of its ${foot.pages_held} pages -- ${Object.entries(foot.by).map(([name, n]) => `${n} ${name}`).join(', ')} --, ${foot.keys} keys set from what was kept and ${foot.changes} changes with it, ${foot.whole} set whole, each time the pages a whole run sets, a footnote on another page behind a key ${foot.moved} times, up to ${foot.most} parts of footnotes and ${foot.parted} footnotes parted; ${foot_poisoned.steps} more with released pages overwritten; ${held_line.keys} keys before and in a sequence in which no line ends (inhibit-line-breaks?), ${held_line.kept} set from what was kept, the pages those of a whole run; ${counted.changes} changes in a document whose paragraphs say their numbers, each set with what was kept and the numbers those of a whole run; ${typed_twice.runs} runs of five output types in one instance, each writing what an instance of its own writes; a key and a change in a document set with an indirect sosofo answered 'whole'; ${told.said} mistakes said by a run in pieces as a whole run says them; ${lasting.changes} changes beside a document type of 2000 declarations, each taking the one the run before read: ${(lasting.left / Math.max(1, lasting.changes - lasting.whole) / (1 << 20)).toFixed(1)} MB left behind a change where a setting takes ${(growing.took / (1 << 20)).toFixed(0)}, the document set whole by the session ${lasting.whole} times, the memory the ${(lasting.memory / (1 << 20)).toFixed(0)} MB it was and no stylesheet read; ${growing.changes} more without room for what they leave: set whole ${growing.whole} times and each a new instance, never more than ${(growing.memory / (1 << 20)).toFixed(0)} MB)`);
