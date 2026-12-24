// tests/dazzle/origins.mjs -- the origins of a page description (`-t canvas
// --origins`): which characters of the document the text of a page is.
//
//   node origins.mjs <dazzle> <pdf-fixtures-dir> <origins-dir> <work-dir>
//
// Every document is set twice, without and with --origins, and its own
// characters are asked of the engine a second way that has nothing to do
// with pages: origins/text.dsl writes them out element by element through
// the grove primitives of the style language (`-t sgml`).
//
// Checked for every document:
//  - the pages are the same with and without: --origins only adds "lines"
//    and "marks", and "notes" on a page with footnotes at its foot;
//  - a line has a height, and its placement path lies in it;
//  - a run lies in its line and not before the run before it (the text
//    of a formula is in none: the formula is one run of no characters); one that a
//    text operation draws begins where that operation's advances put its
//    first character, and the runs of an operation are its characters, each
//    once, in their order;
//  - a run of an element IS that element's characters at the run's offset --
//    the text of the operation one for one, and nothing but white space
//    where the run is a space;
//  - a mark names an element of the document, and says where it begins
//    among the lines of its page: in one of them, or before one -- the
//    marks in the order the page is read in;
//  - a mark in a line says how its element sets its text -- the size,
//    the baseline of that text in the line, slanted or bold --, and no
//    other mark does; in `all` an emphasis says slanted and an element
//    whose rule makes no sequence does not;
//  - a line set again (a header, a footer, the head of a table on a later
//    page) says so, and no other does: in `book` the head of the table is
//    set again on the page its table goes on to, the same characters as
//    where the table begins, and the header and the footer of every page;
//    in `all` the head of the pages;
//  - only a page with footnotes at its foot says "notes", and only
//    `footnotes` has such pages: every part of a footnote is of an element
//    that calls one, it names lines and marks of its page that follow
//    those of the part before, its lines stand in its box, one part under
//    the other, and under every line of the page that is no footnote's and
//    not set again; the lines of a footnote's paragraphs are in such parts
//    and no other line is -- also the footnote called in the head of the
//    pages, which is on no page a second time, and the one called in the
//    head of a table, which the next page sets again; a footnote parted
//    goes on first at the foot of the next page; every character of a
//    footnote has its one place; a page of the document has none; and
//    "calls" says where each is called, once, in a line of the text of
//    the page its first part stands on.
// And for origins/all.sgml, where every way text gets onto a page is used
// once: every character of the document that is no white space and no soft
// hyphen has exactly ONE place outside the head of the pages, every element
// is marked once, and the whole page description is the golden.
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import process from 'node:process';

const [dazzle, fixtures, origins, work] = process.argv.slice(2).map(p => resolve(p));
if (!work) {
  console.log('usage: node origins.mjs <dazzle> <pdf-fixtures-dir> <origins-dir> <work-dir>');
  process.exit(2);
}

// the directory, the name, and the directory of its font files as
// tests/dazzle/pdf/run.sh has it
const DOCUMENTS = [
  [fixtures, 'book', ''], [fixtures, 'goto', ''], [fixtures, 'fonts', 'fonts'], [fixtures, 'kern', 'fonts'],
  [fixtures, 'svg', 'fonts'], [fixtures, 'math', 'mathfonts'], [fixtures, 'footnotes', ''], [origins, 'all', ''], [origins, 'cells', ''],
];
const SPACE = new Set([0x20, 0x09, 0x0A, 0x0D, 0x200B]);
// the elements of origins/all.sgml that its stylesheet makes paragraphs for
const PARAGRAPHS = 'c empty note p pre title trim';
const points = text => Array.from(text, c => c.codePointAt(0));

const failures = [];
const fail = text => { if (failures.length < 12) failures.push(text); };

function run(dir, fonts, args, more = {}) {
  const env = { ...process.env, DAZZLE_FONTS: fonts, SP_CHARSET_FIXED: 'YES', SP_ENCODING: 'XML', ...more };
  return execFileSync(dazzle, args, { cwd: dir, env, maxBuffer: 1 << 28 });
}

let total_lines = 0, total_runs = 0, total_characters = 0;
let moded_lines = 0;
// the marks in a line, which say how their element sets its text, and those of an emphasis among them
let said_how = 0, slanted = 0;
// the parts of footnotes at the foot of pages, and the footnotes that have more than one
let note_parts = 0, parted = 0;
for (const [dir, name, fonts] of DOCUMENTS) {
  const plain_path = join(work, name + '.json'), with_path = join(work, name + '.origins.json');
  run(dir, fonts, ['-t', 'canvas', '-o', plain_path, '-d', name + '.dsl', name + '.sgml']);
  run(dir, fonts, ['-t', 'canvas', '--origins', '-o', with_path, '-d', name + '.dsl', name + '.sgml']);
  // the elements' own characters: [name, code points], in the document's order
  // (a record end as the one character it is: the system's line terminator
  // would write CR LF on Windows)
  const records = run(dir, fonts, ['-t', 'sgml', '-d', join(origins, 'text.dsl'), name + '.sgml'], { SP_LINE_TERM: 'lf' })
    .toString('utf8').split('').slice(1);
  const names = records.map(record => record.split('')[0].toLowerCase());
  const elements = records.map(record => points(record.split('')[1]));

  const plain = JSON.parse(readFileSync(plain_path, 'utf8'));
  const doc = JSON.parse(readFileSync(with_path, 'utf8'));
  const stripped = JSON.parse(JSON.stringify(doc));
  for (const page of stripped.pages) {
    if (!Array.isArray(page.lines) || !Array.isArray(page.marks)) fail(`${name}: a page without "lines" or "marks"`);
    delete page.lines;
    delete page.marks;
    if (page.notes !== undefined && (name !== 'footnotes' || !Array.isArray(page.notes) || page.notes.length === 0)) fail(`${name}: a page says ${JSON.stringify(page.notes)} of footnotes`);
    delete page.notes;
    if (page.calls !== undefined && (name !== 'footnotes' || !Array.isArray(page.calls) || page.calls.length === 0)) fail(`${name}: a page says ${JSON.stringify(page.calls)} of footnotes called`);
    delete page.calls;
  }
  if (JSON.stringify(stripped) !== JSON.stringify(plain)) fail(`${name}: the pages differ with --origins`);

  // how often each character of the document is set, outside a mode
  const set = new Map();
  const marked = new Map();
  // the elements a paragraph of a line was made for
  const paragraphs = new Set();
  // the elements whose mark says a paragraph was made for them
  const made = new Set();
  let in_mode = 0;
  // the lines set again, and the characters of the document in them and
  // in the others
  let again_lines = 0;
  const again_set = new Set(), first_set = new Set();
  // the footnote whose part was the last of the page before, and whether
  // it ended there
  let open_note = -1, pages_without = 0, calls_said = 0;
  const called = new Set();
  const parts_of = new Map();
  doc.pages.forEach((page, p) => {
    const at = `${name} page ${p + 1}`;
    if (name === 'footnotes') {
      const notes = page.notes ?? [];
      if (notes.length === 0) pages_without++;
      let line_at = -1, mark_at = 0, under = 0;
      const noted = new Set();
      notes.forEach((part, k) => {
        const [element, nx, top, width, height, from, to, mark_from, mark_to] = part;
        note_parts++;
        parts_of.set(element, (parts_of.get(element) ?? 0) + 1);
        if (part.length !== 9 || names[element] !== 'fn') fail(`${at}: a part of a footnote of element ${element} (${names[element]}): ${JSON.stringify(part)}`);
        if (!(from >= 0 && from <= to && to <= page.lines.length && (line_at < 0 || from === line_at) && mark_from === (k === 0 ? mark_from : mark_at) && mark_from <= mark_to && mark_to <= page.marks.length))
          fail(`${at}: the part ${JSON.stringify(part)} does not follow the one before it among the lines and marks`);
        if (!(top >= under && height >= 0 && top + height <= page.height && width > 0)) fail(`${at}: the part ${JSON.stringify(part)} is not under the one before it`);
        // (a footnote that goes on from the page before: the first here)
        if (open_note >= 0 && k === 0 && element !== open_note) fail(`${at}: the footnote of element ${open_note} does not go on first`);
        if (parts_of.get(element) > 1 && k !== 0) fail(`${at}: the footnote of element ${element} goes on behind another`);
        for (let l = from; l < to; l++) {
          const line = page.lines[l];
          noted.add(l);
          if (!(line[0] >= nx && line[1] >= top && line[1] + line[3] <= top + height && line[7] !== 1)) fail(`${at}: line ${l + 1} is not in its part ${JSON.stringify(part)}`);
        }
        for (let m = mark_from; m < mark_to; m++)
          if (!(page.marks[m][2] >= top && page.marks[m][2] <= top + height)) fail(`${at}: the mark ${JSON.stringify(page.marks[m])} is not in its part ${JSON.stringify(part)}`);
        line_at = to;
        mark_at = mark_to;
        under = top + height;
      });
      // where they are called: in a line of the text, behind the one
      // called before -- and a footnote that begins on this page is
      // called on it
      let called_at = [-1, -1];
      for (const call of page.calls ?? []) {
        const [element, line, cx] = call, there = page.lines[line];
        calls_said++;
        if (call.length !== 3 || names[element] !== 'fn' || !there || noted.has(line) || there[7] === 1 || !(cx >= there[0] && cx <= there[0] + there[2] + 1))
          fail(`${at}: a footnote is called at ${JSON.stringify(call)}`);
        if (line < called_at[0] || (line === called_at[0] && cx < called_at[1] && !(page.lines[line][1] !== page.lines[called_at[0]][1]))) fail(`${at}: the call ${JSON.stringify(call)} comes behind one behind it`);
        called_at = [line, cx];
        called.add(element);
      }
      for (const [element] of notes) if (!called.has(element)) fail(`${at}: the footnote of element ${element} stands here and is called on no page up to it`);
      const first = notes.length > 0 ? notes[0][2] : Infinity;
      page.lines.forEach((line, l) => {
        const of_note = line[6] >= 0 && names[line[6]] === 'fp';
        if (of_note !== noted.has(l)) fail(`${at}: line ${l + 1}, of the paragraph of element ${line[6]} (${names[line[6]]}), is ${noted.has(l) ? '' : 'not '}in a part of a footnote`);
        if (!noted.has(l) && line[7] !== 1 && line[1] + line[3] > first) fail(`${at}: line ${l + 1} reaches under where the footnotes begin`);
      });
      // whether the last footnote of the page goes on: its last character
      // is not set yet
      open_note = -1;
      if (notes.length > 0) {
        const last = notes[notes.length - 1], lines = page.lines.slice(last[5], last[6]);
        const runs = lines.flatMap(line => line[5]).filter(r => r[5] >= 0);
        const end = runs[runs.length - 1];
        if (end && end[6] + end[4] < elements[end[5]].length - 1) open_note = last[0];
      }
    }
    const covered = new Map();
    let read = 0;
    for (const mark of page.marks) {
      const [element, mx, , paragraph, line, within, size, base, how] = mark;
      if (!(element >= 0 && element < elements.length)) fail(`${at}: a mark of element ${element}, of ${elements.length}`);
      // a mark in a line says how its element sets its text: the size,
      // where the baseline of that text is, and 1 for slanted, 2 for bold
      if (mark.length !== 6) {
        const there = page.lines[line];
        if (mark.length !== 9 || within !== 1 || !(Number.isInteger(size) && size > 0) || ![0, 1, 2, 3].includes(how)
          || !(there && Number.isInteger(base) && base >= there[1] && base <= there[1] + there[3] + size))
          fail(`${at}: the mark of element ${element} says ${JSON.stringify(mark.slice(6))} of how it sets its text`);
        else {
          said_how++;
          // (the emphasis of origins/all.sgml is a sequence set slanted;
          // an element whose rule makes none is as the text around it)
          if (name === 'all' && names[element] === 'em' && (how & 1) !== 1) fail(`${at}: the mark of an em does not say its text is slanted`);
          if (name === 'all' && names[element] === 'plain' && how !== 0) fail(`${at}: the mark of an element without a sequence says ${how}`);
          if (name === 'all' && names[element] === 'em') slanted++;
        }
      }
      marked.set(element, (marked.get(element) || 0) + 1);
      if (paragraph !== 0 && paragraph !== 1) fail(`${at}: the mark of element ${element} says ${paragraph} of its paragraph`);
      if (paragraph === 1) made.add(element);
      // where it begins among the lines: in the line (which is there, and
      // the mark in it), or before it -- or behind the last line
      const there = page.lines[line];
      if (!Number.isInteger(line) || line < 0 || line > page.lines.length || (within !== 0 && within !== 1)
        || (within === 1 && !(there && mx >= there[0] && mx <= there[0] + there[2] + 1)))
        fail(`${at}: the mark of element ${element} is ${within === 1 ? 'in' : 'before'} line ${line} of ${page.lines.length}`);
      if (line < read) fail(`${at}: the mark of element ${element} at line ${line} comes behind one at line ${read}`);
      read = line;
    }
    page.lines.forEach((line, l) => {
      const [x, top, width, height, baseline, runs, paragraph, again, moded] = line;
      const here = `${at} line ${l + 1}`;
      total_lines++;
      // (0 only before a ninth number: the element a paragraph was made for in a mode)
      if (again !== undefined && again !== 1 && !(again === 0 && moded !== undefined)) fail(`${here}: says ${again} of being set again`);
      if (moded !== undefined) {
        moded_lines++;
        if (!Number.isInteger(moded) || moded < 0 || paragraph !== -1) fail(`${here}: a paragraph made in a mode for element ${moded}, beside the paragraph ${paragraph}`);
      }
      if (again === 1) again_lines++;
      // the element the line's paragraph was made for, or -1
      if (!Number.isInteger(paragraph) || paragraph < -1 || paragraph >= elements.length) fail(`${here}: the paragraph is element ${paragraph}, of ${elements.length}`);
      if (paragraph >= 0) paragraphs.add(paragraph);
      if (!(height > 0 && baseline > top && baseline < top + height)) fail(`${here}: top ${top}, height ${height}, baseline ${baseline}`);
      if (!(width >= 0 && top >= 0 && top + height <= page.height)) fail(`${here}: not on its page`);
      let before = x;
      for (const r of runs) {
        const [rx, rwidth, op, char, count, element, offset, mode] = r;
        total_runs++;
        if (rx < before || rx < x || rx + rwidth > x + width + 1) fail(`${here}: run ${JSON.stringify(r)} outside its line or before the run before it`);
        before = rx;
        let text = null;
        if (op >= 0) {
          const o = page.ops[op];
          if (!o || o[0] !== 'text') { fail(`${here}: run ${JSON.stringify(r)} is no text operation`); continue; }
          text = points(o[6]);
          if (char !== (covered.get(op) || 0)) fail(`${here}: run ${JSON.stringify(r)} does not go on where the operation's last run ended`);
          covered.set(op, char + count);
          const units = doc.fonts[o[3]].units, spacing = o[8] || 0;
          const advance = n => Math.trunc(o[7].slice(0, n).reduce((a, b) => a + b, 0) * o[4] / units) + spacing * n;
          if (rx !== o[1] + advance(char) || rwidth !== advance(char + count) - advance(char))
            fail(`${here}: run ${JSON.stringify(r)} is not where the advances of its operation put it`);
          text = text.slice(char, char + count);
          if (text.length !== count) fail(`${here}: run ${JSON.stringify(r)} past the end of its operation`);
        } else if (count === 0 ? element !== -1 : count < 1) fail(`${here}: run ${JSON.stringify(r)} is neither a space nor a box`);
        if (element < 0) continue;
        const own = elements[element];
        if (!own || offset < 0 || offset + count > own.length) { fail(`${here}: run ${JSON.stringify(r)} outside element ${element}`); continue; }
        for (let k = 0; k < count; k++) {
          const c = own[offset + k];
          // an SDATA entity reference is whatever the stylesheet maps it to
          const same = text ? (c === text[k] || c === 0xFFFC) : SPACE.has(c);
          if (!same) { fail(`${here}: run ${JSON.stringify(r)} is not the characters of element ${element} at ${offset}`); break; }
          total_characters++;
          (again === 1 ? again_set : first_set).add(element + ':' + (offset + k));
          if (mode) in_mode++;
          else set.set(element + ':' + (offset + k), (set.get(element + ':' + (offset + k)) || 0) + 1);
        }
      }
    });
    for (const [op, n] of covered)
      if (n !== points(page.ops[op][6]).length) fail(`${at}: operation ${op} has ${points(page.ops[op][6]).length} characters, its runs ${n}`);
  });

  for (const e of paragraphs)
    if (!made.has(e)) fail(`${name}: a line is of the paragraph of element ${e}, whose mark does not say a paragraph was made for it`);
  if (name === 'book') {
    // a header and a footer on every page; and the head of the table
    // again: characters of the document that are set where it begins too
    if (again_lines < 2 * doc.pages.length) fail(`book: ${again_lines} lines set again on ${doc.pages.length} pages`);
    const twice = [...again_set].filter(c => first_set.has(c));
    if (twice.length === 0 || twice.some(c => names[Number(c.split(':')[0])] !== 'c'))
      fail(`book: ${twice.length} characters are set again and where they belong, of ${[...new Set(twice.map(c => names[Number(c.split(':')[0])]))].join(' ')}`);
  }
  if (name === 'all' && again_lines === 0) fail('all: no line of the head of the pages says it is set again');
  if (name === 'footnotes') {
    const calls = names.filter(n => n === 'fn').length;
    // (one of them is called in another and stands where it is called)
    if (parts_of.size !== calls - 1) fail(`footnotes: ${parts_of.size} of ${calls} footnotes have a part at the foot of a page`);
    if (calls_said !== calls - 1 || called.size !== calls - 1) fail(`footnotes: ${calls_said} calls of ${called.size} footnotes are said, of ${calls - 1}`);
    parted += [...parts_of.values()].filter(n => n > 1).length;
    if (pages_without === 0) fail('footnotes: no page without footnotes');
    elements.forEach((own, element) => {
      if (names[element] !== 'fp') return;
      own.forEach((c, offset) => {
        const n = set.get(element + ':' + offset) || 0;
        if (!SPACE.has(c) && c !== 0xAD ? n !== 1 : n > 1) fail(`footnotes: character ${offset} of element ${element} is set ${n} times`);
      });
    });
  }
  if (name === 'cells') {
    // The cells are made by the rule of their row: the paragraph of a cell
    // is the cell's all the same -- of the one that has text of its own,
    // of the one whose text is all in an element, and of the one that
    // holds paragraphs (whose lines are those paragraphs'). The cell
    // without content takes nothing: its paragraph stays the row's, and
    // has no line.
    const lines_of = n => [...paragraphs].filter(e => names[e] === n).length;
    const made_for = n => [...made].filter(e => names[e] === n).length;
    if (lines_of('c') !== 2 || made_for('c') !== 3 || lines_of('p') !== 4 || lines_of('r') !== 0 || made_for('r') !== 1)
      fail(`cells: lines of the paragraphs of ${lines_of('c')} cells, ${lines_of('p')} paragraphs and ${lines_of('r')} rows; paragraphs made for ${[...made].map(e => names[e]).join(' ')}`);
    for (const e of made) if (marked.get(e) !== 1) fail(`cells: the element ${e} (${names[e]}) a paragraph was made for is marked ${marked.get(e) || 0} times`);
    // A paragraph without content BEHIND the paragraphs of its cell sets
    // no line: its mark says where it begins, and that is under the last
    // line of the cell -- not at the top of the cell, where the cell
    // without content begins.
    const bare = elements.findIndex((own, e) => names[e] === 'p' && own.length === 0);
    let under = false;
    for (const page of doc.pages)
      for (const [element, , y] of page.marks) {
        if (element !== bare) continue;
        const before = page.lines.filter(line => line[6] === bare - 1), last = before[before.length - 1];
        under = !!last && y >= last[1] + last[3];
        if (!under) fail(`cells: the paragraph without content behind two paragraphs of a cell begins at ${y}, and the line before it ends at ${last ? last[1] + last[3] : 'no line'}`);
      }
    if (!under) fail('cells: no mark of the paragraph without content in a cell');
  }
  if (name !== 'all') continue;
  // every character once
  elements.forEach((own, element) => own.forEach((c, offset) => {
    const n = set.get(element + ':' + offset) || 0;
    const shown = !SPACE.has(c) && c !== 0xAD;
    if (shown ? n !== 1 : n > 1) fail(`all: character ${offset} of element ${element} (U+${c.toString(16)}) is set ${n} times`);
  }));
  if (in_mode === 0) fail('all: nothing of the head of the pages is told apart as set in a mode');
  // the paragraphs of all.sgml are made for these, and for no other element
  // (one of them has no line: the empty one, which only its mark tells)
  const makers = [...made].map(e => names[e]).filter((n, i, a) => a.indexOf(n) === i).sort().join(' ');
  if (makers !== PARAGRAPHS) fail(`all: paragraphs are made for "${makers}", not for "${PARAGRAPHS}"`);
  if (![...made].some(e => !paragraphs.has(e))) fail('all: no paragraph without a line is told by its mark alone');
  for (let element = 0; element < elements.length; element++)
    if (marked.get(element) !== 1) fail(`all: element ${element} is marked ${marked.get(element) || 0} times`);
  const golden = join(origins, 'all.expected.json');
  if (process.env.ORIGINS_UPDATE === '1') writeFileSync(golden, readFileSync(with_path));
  if (!existsSync(golden) || Buffer.compare(readFileSync(golden), readFileSync(with_path)) !== 0)
    fail(`all: the page description is not ${golden} (ORIGINS_UPDATE=1 writes it)`);
}

if (failures.length > 0) {
  for (const f of failures) console.log('dazzle-origins: FAIL ' + f);
  process.exit(1);
}
// (the book sets the titles of its chapters and the first paragraphs of its items in a mode)
if (moded_lines === 0) { console.log('dazzle-origins: FAIL no line names the element its paragraph was made for in a mode'); process.exit(1); }
if (slanted === 0) { console.log('dazzle-origins: FAIL no mark says that an emphasis sets its text slanted'); process.exit(1); }
if (parted < 2) { console.log(`dazzle-origins: FAIL ${parted} footnotes stand in parts on two pages`); process.exit(1); }
console.log(`dazzle-origins: PASS (${DOCUMENTS.length} documents, ${total_lines} lines, ${moded_lines} of them of a paragraph made in a mode, ${total_runs} runs, ${total_characters} characters of the documents at their place; ${said_how} marks in a line say how their element sets its text; ${note_parts} parts of footnotes at the foot of their pages, ${parted} footnotes in two)`);
