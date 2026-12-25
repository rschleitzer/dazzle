// tests/dazzle/long.mjs -- a long document and a long session: what a key
// costs in a book, and the memory over hundreds of changes (web/engine.mjs
// `Session`, web/engine.scaly), with the stylesheets for DocBook the book
// of this repository is set with.
//
//   node long.mjs <built-dir> <book-dir> [changes]
//
// <built-dir> holds engine.wasm, wasi.mjs, library.mjs and engine.mjs
// (web/build.sh), <book-dir> is book/: its docbook/ has the document type,
// the SGML declaration and the stylesheets (docbook/dsssl/dazy.dsl).
//
// Checked:
//  - THE WORK OF A KEY, counted in pages laid out (`laid` of an answer),
//    which is the same on every machine. A book of thirty chapters, each a
//    page sequence, with an index in two balanced columns at its back: a
//    setting lays the document out several times -- to measure, for the
//    balance, to set the pages. A character typed into a paragraph of a
//    chapter in the middle lays out that chapter, twice, and says one
//    page; so does a paragraph split there and two made one; and the pages
//    are those a run of the whole document sets. An engine that lays the
//    document out for a key lays out a hundred times as many. The columns
//    of the index are balanced in its page sequence: a setting lays out
//    fewer pages than four times the document's. A line more in a chapter
//    that moves a term of the index to the next page is another index: the
//    document is laid out, and the pages are those of a whole run again.
//    And a hundred and fifty keys one behind the other in one chapter leave
//    the pages a whole run sets.
//  - WRITING. The Enter key at the end of a paragraph makes an empty
//    paragraph, and the first character typed into it is set from what
//    the session kept, like every key behind it: the text goes into the
//    paragraph that was made for the element. Forty times, with room for
//    what a few changes leave: no key behind an Enter key is answered
//    'whole', also not behind an Enter key the session answered by the
//    document set whole, and the pages are those of a whole run.
//  - THE MEMORY OVER HUNDREDS OF CHANGES. A paragraph split and two made
//    one, again and again, in chapters all over a smaller book, with room
//    for what a few changes leave: every change is answered as a change --
//    the session sets the document whole by itself where the room is used
//    up (`anew`), and says the pages that are other than those it holds,
//    moved where elements came or went --, the stylesheet is read for none
//    of them, the memory is to the byte what it was after the first
//    settings, and the pages are those of a whole run on the way and at
//    the end.
//  - A PAGE THAT CANNOT HAVE MORE MEMORY: the same in copies of the module
//    whose memory ends above what a setting takes -- by 24 MB, where less
//    room can be reserved than is asked for and the changes may leave only
//    that; and by 8 MB, where none can be reserved, nor what a setting
//    takes in advance: a change that finds no memory ends the instance,
//    and the session sets the document in a new one. Every change is
//    answered, none with an error or with "no memory", and the pages are
//    those of a whole run.
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import process from 'node:process';
import { pathToFileURL } from 'node:url';

const [built, book, changes_arg = '200'] = process.argv.slice(2);
if (!book) {
  console.log('usage: node long.mjs <built-dir> <book-dir> [changes]');
  process.exit(2);
}
const { MemoryFiles } = await import(pathToFileURL(resolve(built, 'wasi.mjs')));
const { Session } = await import(pathToFileURL(resolve(built, 'engine.mjs')));
const bytes = readFileSync(join(built, 'engine.wasm'));
const module = await WebAssembly.compile(bytes);
const windows = process.platform === 'win32';
const to_wasi = path => windows && /^[A-Za-z]:[\\/]/.test(path) ? '/' + path.replace(/\\/g, '/') : path;
const to_host = path => windows && /^\/[A-Za-z]:(\/|$)/.test(path) ? path.slice(1, 3) + '/' + path.slice(4) : path;
const decoder = new TextDecoder();
const work = to_wasi(resolve(book));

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
const environment = { DAZZLE_FONTS: '', SP_CHARSET_FIXED: 'YES', SP_ENCODING: 'XML' };
const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'long.json', '-d', 'docbook/dsssl/dazy.dsl', 'docbook/xml.dcl', 'long.xml'];

const failures = [];
let failed = 0;
const fail = text => { failed++; if (failures.length < 12) failures.push(text); };

// A book: chapters of sections of paragraphs. The first paragraph of a
// section begins with a term of the index; the others are text alone.
// `written` says the document and, for every section and paragraph, its
// index among the document's elements.
const WORDS = 'the page is set and the line is broken where the measure ends so that every word stands where the reader looks for it and the eye goes on';
function a_book(chapters, sections, paragraphs, sentences) {
  const book = [];
  for (let c = 0; c < chapters; c++) {
    const chapter = [];
    for (let s = 0; s < sections; s++) {
      const section = [];
      for (let p = 0; p < paragraphs; p++) section.push(`Paragraph ${p + 1} of section ${s + 1} in chapter ${c + 1}. ` + (WORDS + '. ').repeat(sentences).trim());
      chapter.push(section);
    }
    book.push(chapter);
  }
  return book;
}
function written(book) {
  let xml = '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE book PUBLIC "-//dazy//DTD DocBook V5.2.1-Based Variant dazy V1.0//EN" "docbook/dazy.dtd">\n'
    + '<book xmlns="http://docbook.org/ns/docbook" version="5.2"><title>A long book</title>\n';
  let element = 2;
  const places = [];
  book.forEach((chapter, c) => {
    xml += `<chapter><title>Chapter ${c + 1}</title>\n`;
    element += 2;
    chapter.forEach((section, s) => {
      const at = element;
      xml += `<section><title>Section ${s + 1} of chapter ${c + 1}</title>\n`;
      element += 2;
      const paragraphs = [];
      section.forEach((text, p) => {
        paragraphs.push(element);
        if (p === 0) {
          xml += `<para><indexterm><primary>term ${c + 1}.${s + 1}</primary></indexterm>${text}</para>\n`;
          element += 3;
        } else {
          xml += `<para>${text}</para>\n`;
          element += 1;
        }
      });
      places.push({ chapter: c, section: s, at, paragraphs });
      xml += '</section>\n';
    });
    xml += '</chapter>\n';
  });
  xml += '<index/>\n</book>\n';
  return { xml, places, elements: element + 1 };
}
const section_of = (places, c, s) => places.find(place => place.chapter === c && place.section === s);

// the pages of a whole run of the document as `files` has it
const whole_files = disk_files();
const whole = new Session(module, { env: environment, cwd: work, files: whole_files });
async function whole_pages(xml) {
  whole_files.write(`${work}/long.xml`, xml);
  const set = await whole.set(args);
  if (set.status !== 0 || set.stderr) { fail(`a whole run: status ${set.status} ${set.stderr.slice(0, 200)}`); return null; }
  return whole.pages.map(page => decoder.decode(page));
}
async function same_pages(session, xml, what) {
  const pages = await whole_pages(xml);
  if (!pages) return false;
  const held = session.pages.map(page => decoder.decode(page));
  if (held.length !== pages.length) { fail(`${what}: ${held.length} pages, and a whole run sets ${pages.length}`); return false; }
  for (let i = 0; i < pages.length; i++)
    if (held[i] !== pages[i]) { fail(`${what}: page ${i + 1} is not the page a whole run sets`); return false; }
  return true;
}

// ---- the work of a key ----
let said_work = '';
{
  const book = a_book(30, 3, 7, 5);
  const files = disk_files();
  const session = new Session(module, { env: environment, cwd: work, files });
  let doc = written(book);
  files.write(`${work}/long.xml`, doc.xml);
  let set = await session.set(args);
  if (set.status !== 0 || set.stderr) fail(`the book: status ${set.status} ${set.stderr.slice(0, 300)}`);
  else {
    const pages = set.count, setting = set.laid;
    if (pages < 100) fail(`the book has ${pages} pages: a hundred and more were meant`);
    if (typeof setting !== 'number' || setting < 2 * pages) fail(`a setting lays out ${setting} pages of ${pages}: the document twice at least`);
    if (setting >= 4 * pages) fail(`a setting lays out ${setting} pages, the document of ${pages} four times and more: the columns of the index are balanced in a layout of the document for every height`);
    // a chapter is so many pages
    const chapter = Math.ceil(pages / book.length) + 1;
    const few = 2 * chapter + 2;
    const works = [];
    const held = async (what, answer, most_said) => {
      if (answer.status !== 0 || answer.stderr) { fail(`${what}: status ${answer.status} ${String(answer.stderr).slice(0, 200)}`); return; }
      works.push(answer.laid);
      if (typeof answer.laid !== 'number' || answer.laid < 1 || answer.laid > few)
        fail(`${what}: ${answer.laid} pages laid out -- a chapter is ${chapter}, laid out twice; the document has ${pages}`);
      if (answer.changed.length < 1 || answer.changed.length > most_said) fail(`${what}: ${answer.changed.length} pages said`);
      await same_pages(session, doc.xml, what);
    };
    // a character typed into a paragraph of the middle
    const place = section_of(doc.places, 15, 1);
    const text = book[15][1][2];
    book[15][1][2] = text.slice(0, 20) + 'x' + text.slice(20);
    doc = written(book);
    await held('a character typed', await session.type(place.paragraphs[2], 0, text.length, book[15][1][2]), 1);
    // ... and taken out again
    book[15][1][2] = text;
    doc = written(book);
    await held('a character taken out', await session.type(place.paragraphs[2], 0, text.length + 1, text), 1);
    // the paragraph split
    book[15][1].splice(2, 1, text.slice(0, 200), text.slice(200));
    doc = written(book);
    files.write(`${work}/long.xml`, doc.xml);
    await held('a paragraph split', await session.change(args, { parent: place.at, at: place.paragraphs[2], was: 1, now: 2 }), chapter);
    // a key in the paragraph that came
    const second = book[15][1][3];
    book[15][1][3] = 'y' + second;
    doc = written(book);
    await held('a character typed into the paragraph that came', await session.type(section_of(doc.places, 15, 1).paragraphs[3], 0, second.length, book[15][1][3]), 1);
    // two made one
    book[15][1].splice(2, 2, book[15][1][2] + book[15][1][3]);
    doc = written(book);
    files.write(`${work}/long.xml`, doc.xml);
    await held('two paragraphs made one', await session.change(args, { parent: place.at, at: place.paragraphs[2], was: 2, now: 1 }), chapter);
    // the Enter key at the end of a paragraph: an empty paragraph comes
    // in, and the first character typed into it is a key like any other
    book[15][1].splice(3, 0, '');
    doc = written(book);
    files.write(`${work}/long.xml`, doc.xml);
    await held('the Enter key at the end of a paragraph', await session.change(args, { parent: place.at, at: place.paragraphs[2], was: 1, now: 2 }), chapter);
    book[15][1][3] = 'p';
    doc = written(book);
    await held('the first character of the paragraph the Enter key made', await session.type(section_of(doc.places, 15, 1).paragraphs[3], 0, 0, 'p'), chapter);
    book[15][1][3] = 'p and the words that follow it';
    doc = written(book);
    await held('the characters behind it', await session.type(section_of(doc.places, 15, 1).paragraphs[3], 0, 1, book[15][1][3]), 1);
    book[15][1].splice(3, 1);
    doc = written(book);
    files.write(`${work}/long.xml`, doc.xml);
    await held('that paragraph gone', await session.change(args, { parent: place.at, at: place.paragraphs[2], was: 2, now: 1 }), chapter);
    // a hand that types: a character put in and taken out, a hundred and
    // fifty times, each set in the chapter alone -- what it draws takes
    // the place of what the chapter's pages drew before, among the
    // operations of all pages, and the pages are those of a whole run
    {
      const typed = section_of(doc.places, 7, 2), was = book[7][2][3];
      let most = 0;
      for (let k = 0; k < 150; k++) {
        const now = k % 2 === 0 ? was.slice(0, 30) + 'z' + was.slice(30) : was;
        const answer = await session.type(typed.paragraphs[3], 0, book[7][2][3].length, now);
        book[7][2][3] = now;
        if (answer.status !== 0) { fail(`key ${k + 1} of a hand that types: status ${answer.status}`); break; }
        most = Math.max(most, answer.laid);
      }
      doc = written(book);
      if (most > few) fail(`a hand that types: ${most} pages laid out for a key`);
      await same_pages(session, doc.xml, 'a hundred and fifty keys in a chapter');
    }
    // lines more, until a term of the index is on the next page: the
    // index is another, and the document is laid out
    let moved = 0, tries = 0, last = null;
    const first = book[15][0][1];
    while (moved === 0 && tries < 12) {
      tries++;
      const before = book[15][0][1];
      book[15][0][1] = before + ' ' + (WORDS + '. ').repeat(3).trim();
      doc = written(book);
      last = await session.type(section_of(doc.places, 15, 0).paragraphs[1], 0, before.length, book[15][0][1]);
      if (last.status !== 0) { fail(`lines more: status ${last.status}`); break; }
      if (last.laid > few) moved = last.laid;
    }
    if (moved === 0) fail(`lines more in a chapter, ${tries} times three sentences: no term of the index went to the next page (the document was never laid out)`);
    else await same_pages(session, doc.xml, 'lines more that move a term of the index');
    void first;
    said_work = `a book of ${pages} pages in ${book.length} page sequences with an index in balanced columns: a setting lays out ${setting} pages, a key or a change in a chapter ${Math.min(...works)} to ${Math.max(...works)} (a chapter is ${chapter - 1} or ${chapter}), and ${moved} where a term of the index went to the next page`;
  }
}

// ---- the memory over hundreds of changes ----
// a paragraph split and two made one, in turn, in sections all over the book
async function changes_in(session, files, book, many, check_every) {
  let doc = written(book), answered = 0, most = 0, steps = 0;
  const stopped = { text: '' };
  for (let k = 0; steps < many && k < many * 4 && stopped.text === ''; k++) {
    const c = (k * 7) % book.length, s = (k * 3) % book[c].length;
    const place = section_of(doc.places, c, s);
    const section = book[c][s];
    let change;
    if (section.length <= 6 && k % 2 === 0) {
      const text = section[1];
      const cut = Math.floor(text.length / 2);
      section.splice(1, 1, text.slice(0, cut), text.slice(cut));
      change = { parent: place.at, at: place.paragraphs[1], was: 1, now: 2 };
    } else if (section.length > 2) {
      section.splice(1, 2, section[1] + section[2]);
      change = { parent: place.at, at: place.paragraphs[1], was: 2, now: 1 };
    } else continue;
    doc = written(book);
    files.write(`${work}/long.xml`, doc.xml);
    const answer = await session.change(args, change);
    steps++;
    if (answer.status !== 0 || answer.stderr) { stopped.text = `change ${k + 1}: status ${answer.status} ${String(answer.stderr ?? '').slice(0, 200)}`; break; }
    answered++;
    most = Math.max(most, session.memory_bytes());
    if (check_every > 0 && steps % check_every === 0 && !await same_pages(session, doc.xml, `change ${k + 1}`)) { stopped.text = `change ${k + 1}: other pages than a whole run`; break; }
  }
  return { doc, answered, steps, most, stopped: stopped.text };
}

const many = Number(changes_arg);
let said_memory = '';
{
  const book = a_book(8, 2, 6, 3);
  const files = disk_files();
  const session = new Session(module, { env: environment, cwd: work, files, room: 40 << 20 });
  files.write(`${work}/long.xml`, written(book).xml);
  // (the first settings find how much to reserve)
  const before = failed;
  let memory = 0, prepared = 0;
  for (let round = 0; round < 3; round++) {
    const set = await session.set(args);
    if (set.status !== 0 || set.stderr) { fail(`the smaller book: status ${set.status} ${set.stderr.slice(0, 300)}`); break; }
    memory = session.memory_bytes();
    prepared = session.prepared;
  }
  if (failed === before) {
    const run = await changes_in(session, files, book, many, 37);
    if (run.stopped !== '') fail(`${many} changes with room for a few: ${run.stopped}`);
    else {
      if (!(session.anew >= 2)) fail(`${run.steps} changes that leave more than the room holds: the session set the document whole by itself ${session.anew} times`);
      if (session.prepared !== prepared) fail(`the stylesheet was read ${session.prepared - prepared} times for ${run.steps} changes`);
      if (run.most > memory) fail(`the memory grew from ${memory} to ${run.most} bytes over ${run.steps} changes`);
      await same_pages(session, run.doc.xml, `after ${run.steps} changes`);
      said_memory = `${run.steps} changes with room for a few, each answered as a change -- ${session.anew} of them by the document set whole to give the memory back, the stylesheet read for none --, ${Math.round(run.most / (1 << 20))} MB of memory throughout`;
    }
  }
}

// ---- writing: the Enter key, and what is typed behind it ----
// The Enter key at the end of a paragraph, the first character of the
// paragraph it made, and one more -- again and again, in sections all
// over a book, with room for what a few changes leave, so that some of
// the Enter keys are answered by the document set whole: no key behind
// an Enter key is answered 'whole', also not behind such a one, and the
// pages are those of a whole run.
let said_writing = '';
{
  const book = a_book(8, 2, 6, 3);
  const files = disk_files();
  const session = new Session(module, { env: environment, cwd: work, files, room: 40 << 20 });
  let doc = written(book);
  files.write(`${work}/long.xml`, doc.xml);
  const before = failed;
  for (let round = 0; round < 2; round++) {
    const set = await session.set(args);
    if (set.status !== 0 || set.stderr) { fail(`writing: status ${set.status} ${set.stderr.slice(0, 300)}`); break; }
  }
  const done = { enters: 0, keys: 0, whole: 0, behind: 0 };
  for (let k = 0; k < 40 && failed === before; k++) {
    const c = (k * 5) % book.length, s = k % book[c].length, section = book[c][s];
    // (not the last paragraph of a section: what a chapter's rule makes
    // behind its last block is the rule's, and a change in the section
    // does not ask it again)
    const at = 1 + k % (section.length - 2);
    const place = section_of(doc.places, c, s);
    section.splice(at + 1, 0, '');
    doc = written(book);
    files.write(`${work}/long.xml`, doc.xml);
    const enter = await session.change(args, { parent: place.at, at: place.paragraphs[at], was: 1, now: 2 });
    if (enter.status !== 0 || enter.stderr) { fail(`writing, Enter key ${k + 1}: status ${enter.status} ${String(enter.stderr ?? '').slice(0, 200)}`); break; }
    done.enters++;
    const made = section_of(doc.places, c, s).paragraphs[at + 1];
    for (const text of ['p', 'pq', 'pq and a word']) {
      const typed = await session.type(made, 0, section[at + 1].length, text);
      section[at + 1] = text;
      doc = written(book);
      done.keys++;
      if (typed.status === 'whole') {
        done.whole++;
        files.write(`${work}/long.xml`, doc.xml);
        const set = await session.set(args);
        if (set.status !== 0) { fail(`writing, key behind Enter key ${k + 1}: the document is not set`); break; }
      } else if (typed.status !== 0) { fail(`writing, key behind Enter key ${k + 1}: status ${typed.status} ${String(typed.stderr ?? '').slice(0, 200)}`); break; }
      else if (enter.whole && text === 'p') done.behind++;
    }
    if (k % 5 === 4) await same_pages(session, doc.xml, `writing, behind Enter key ${k + 1}`);
  }
  if (failed === before) {
    await same_pages(session, doc.xml, `writing, ${done.enters} Enter keys`);
    if (done.whole > 0) fail(`writing: ${done.whole} of ${done.keys} keys behind an Enter key were answered 'whole' -- the document was set for a character typed into the paragraph the Enter key made`);
    if (!(session.anew >= 2) || done.behind < 1) fail(`writing: ${session.anew} Enter keys were answered by the document set whole, and ${done.behind} first characters typed behind such a one`);
    said_writing = `${done.enters} times the Enter key at the end of a paragraph and three keys into the paragraph it made, none of the ${done.keys} answered 'whole' -- ${done.behind} of them the first character behind an Enter key the session answered by the document set whole`;
  }
}

// ---- a page that cannot have more memory ----
// a copy of the module whose memory is at most so many megabytes
function capped(module_bytes, megabytes) {
  const leb = n => { const out = []; do { let x = n & 0x7f; n >>>= 7; if (n) x |= 0x80; out.push(x); } while (n); return out; };
  const read = at => { let n = 0, shift = 0, i = at; for (;;) { const x = module_bytes[i++]; n |= (x & 0x7f) << shift; shift += 7; if (!(x & 0x80)) break; } return [n >>> 0, i]; };
  const parts = [module_bytes.subarray(0, 8)];
  let at = 8;
  while (at < module_bytes.length) {
    const id = module_bytes[at];
    const [size, body] = read(at + 1);
    if (id === 5) {
      // the memory section: one memory, its flags, its first size, its last
      const [count, flags_at] = read(body);
      const [flags, initial_at] = read(flags_at);
      const [initial, behind] = read(initial_at);
      const rest = flags & 1 ? read(behind)[1] : behind;
      const section = [...leb(count), flags | 1, ...leb(initial), ...leb(megabytes * 16), ...module_bytes.subarray(rest, body + size)];
      parts.push(Uint8Array.from([5, ...leb(section.length), ...section]));
    } else parts.push(module_bytes.subarray(at, body + size));
    at = body + size;
  }
  let length = 0;
  for (const part of parts) length += part.length;
  const out = new Uint8Array(length);
  let to = 0;
  for (const part of parts) { out.set(part, to); to += part.length; }
  return out;
}
let said_capped = '';
{
  const book = a_book(8, 2, 6, 3);
  // what a setting of it takes, in a session that reserves no room
  const probe_files = disk_files();
  const probe = new Session(module, { env: environment, cwd: work, files: probe_files, room: 0 });
  probe_files.write(`${work}/long.xml`, written(book).xml);
  const before = failed;
  let taken = 0;
  for (let round = 0; round < 3; round++) {
    const set = await probe.set(args);
    if (set.status !== 0 || set.stderr) { fail(`the smaller book without room: status ${set.status} ${set.stderr.slice(0, 300)}`); break; }
    taken = probe.memory_bytes();
  }
  for (const [above, count] of [[24, Math.min(many, 60)], [8, Math.min(many, 16)]]) {
    if (failed !== before || taken === 0) break;
    const most = Math.ceil(taken / (1 << 20)) + above;
    const copy = a_book(8, 2, 6, 3);
    const files = disk_files();
    const session = new Session(await WebAssembly.compile(capped(bytes, most)), { env: environment, cwd: work, files });
    files.write(`${work}/long.xml`, written(copy).xml);
    const set = await session.set(args);
    if (set.status !== 0 || set.stderr) { fail(`the smaller book in ${most} MB: status ${set.status} ${set.stderr.slice(0, 300)}`); break; }
    const run = await changes_in(session, files, copy, count, 0);
    if (run.stopped !== '') { fail(`${count} changes in a memory of ${most} MB: ${run.stopped}`); break; }
    if (run.most > most << 20) fail(`the memory is ${run.most} bytes, and ${most} MB were all there is`);
    if (!(session.anew >= 1)) fail(`${run.steps} changes in a memory of ${most} MB, which holds a setting and ${above} MB: the session set the document whole by itself ${session.anew} times`);
    await same_pages(session, run.doc.xml, `after ${run.steps} changes in a memory of ${most} MB`);
    said_capped += `${said_capped ? '; ' : ''}${run.steps} changes in a module that cannot have more than ${most} MB (a setting takes ${Math.round(taken / (1 << 20))}): each answered, ${session.anew} by the document set whole, in ${session.prepared} instances`;
  }
}

if (failures.length > 0) {
  for (const failure of failures) console.log('dazzle (long): FAIL ' + failure);
  process.exit(1);
}
console.log(`dazzle (long): PASS (${said_work}; ${said_memory}; ${said_writing}; ${said_capped})`);
