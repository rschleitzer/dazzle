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
//    it is then sets, every one, with their origins; a key that cannot be
//    set from what is kept says so and changes nothing; and all of it with
//    every released page overwritten (SCALY_POISON);
//  - a key in the title leaves the foot of the pages, which the stylesheet
//    makes of the title as a string, as it was -- and the next setting of
//    the whole document says those pages.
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
  { fonts: '', documents: ['book', 'goto'] },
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
const MIXED = new Set(['title', 'p', 'note', 'trim', 'em', 'plain', 'pre', 'c']);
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

const count = Number(keys_arg);
const plain = await keys(count, {}, 'keys');
const poisoned = plain ? await keys(Math.min(count, 40), { SCALY_POISON: '1' }, 'keys with released pages overwritten') : null;

if (failures.length > 0 || !plain || !poisoned) {
  for (const f of failures) console.log('dazzle (session): FAIL ' + f);
  process.exit(1);
}
console.log(`dazzle (session): PASS (${documents} documents set ${settings} times, their pages apart the page descriptions, the stylesheet read ${read} times; ${plain.keys} keys in a document of ${plain.pages_held} pages: ${plain.kept} set from what was kept -- ${Object.entries(plain.by).map(([name, n]) => `${n} in ${name}`).join(', ')} --, ${(plain.pages / plain.kept).toFixed(1)} pages other a key, each time the pages a whole run sets but for the string made of the title (${plain.title} keys), ${plain.whole} not to be had and set whole; ${poisoned.keys} more with released pages overwritten)`);
