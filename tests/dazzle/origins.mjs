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
//    and "marks", "notes" on a page with footnotes at its foot, and which
//    rule made each of them ("by", "rules" and "taken" of a page);
//  - which rule: every line and every mark of a page says one, and a run
//    says its own where that is another than its line's; what they say is
//    an entry of the page's "taken", which names a rule of the page and
//    the entry it was come to from, one said before it; a page says the
//    rules it names and no other, each once; a rule is written in a file
//    that is there, at a place of it where that kind of rule begins; a
//    line of a paragraph made in a mode says a rule taken in a mode; in
//    `rules`
//    (origins/rules.sgml, every way a rule comes to set something, once)
//    each part of the page says the rule its stylesheet has for it and
//    the rules that one was come to from: a root rule, a rule in a mode
//    asked for by another, a mode that goes on with the rules of the
//    initial one, the rule of an ID, a rule that goes on to the next one
//    (next-match), a default rule, a cell whose paragraph the rule of its
//    row made, and an element no rule matches;
//  - a line has a height, and its placement path lies in it;
//  - a run lies in its line and not before the run before it (the text
//    of a formula is in none: the formula is one run of no characters); one that a
//    text operation draws begins where that operation's advances put its
//    first character, and the runs of an operation are its characters, each
//    once, in their order;
//  - a run of an element IS that element's characters at the run's offset --
//    the text of the operation one for one, and nothing but white space
//    where the run is a space;
//  - a blank beside a zero width space is a blank: set, once, with its own
//    place, in the same text as the zero width space or in the next
//    (origins/spaces.sgml); and an area in a line is a box, a run of no
//    characters as wide as the area, its text lines of their own;
//  - the page of an element that is marked where its content takes a
//    paragraph (a cell made by the rule of its row) is known without the
//    origins as with them (origins/cells.sgml says it in its last line);
//  - a mark names an element of the document, and says where it begins
//    among the lines of its page: in one of them, or before one -- the
//    marks in the order the page is read in;
//  - the mark of a paragraph that set nothing says how it would set its
//    text: ten numbers, the last how high its line would be, the baseline
//    in that line as a line of a paragraph like it has it;
//  - what sets nothing at the end of a page sequence is marked on the
//    last page of that sequence (origins/ends.sgml), and a rule of no
//    length draws nothing; a paragraph without content there whose line
//    the page has no room for is marked under the last line, with an
//    eleventh number, 1 -- and the same paragraph with a letter in it is
//    the first line of a page more;
//  - what sets nothing at the end of an area that is filled by itself --
//    an included-container-area, the region of a port that is not the
//    principal one -- is marked in that area, under its last line
//    (origins/held.sgml);
//  - a line kept as it is that was broken (lines: 'asis-wrap) has
//    asis-wrap-char at its end as text of the stylesheet's -- a run of no
//    element --, the line behind it begins asis-wrap-indent in, and a
//    line that ends where the document ends it has neither (wraps.sgml of
//    the pdf suite);
//  - a line that ends in a word parted because it is wider than its line
//    has word-wrap-char at its end as text of the stylesheet's -- a run of
//    no element, the last of its line, within the room of the line --, a
//    line that ends behind one of break-after-chars or before one of
//    break-before-chars has nothing put in,
//    and no line of a paragraph runs over its edge (names.sgml of the pdf
//    suite);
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
  [origins, 'rules', ''], [origins, 'ends', ''], [origins, 'held', ''], [origins, 'spaces', ''], [fixtures, 'wraps', ''], [fixtures, 'names', ''], [fixtures, 'keeps', ''], [fixtures, 'boxes', ''], [fixtures, 'tables', ''],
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
// the marks of paragraphs that set nothing, and those beside a line of a paragraph of their kind
let said_empty = 0, like_seen = 0;
// the lines of the listings of wraps.sgml that have the stylesheet's
// character at their end, and those indented behind a line that was broken
let wrap_glyphs = 0, wrap_indents = 0;
// the lines of names.sgml that end in a word with the stylesheet's
// character behind it, and those that end behind a character a name may
// be broken behind, with nothing put in
let word_glyphs = 0, name_places = 0, before_places = 0;
// the elements of origins/ends.sgml marked on the page of their chapter,
// and the paragraphs without content there that say their line has no room
let ends_marked = 0, no_room = 0;
// the elements of origins/held.sgml that set nothing at the end of an area
// filled by itself, marked in it
let held_marked = 0;
// the parts of footnotes at the foot of pages, and the footnotes that have more than one
let note_parts = 0, parted = 0;
// the rules said, how often one was come to in another way, and the runs that say a rule of their own
let rules_said = 0, taken_said = 0, runs_by = 0;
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
    if (!Array.isArray(page.by) || page.by.length !== 3 || !Array.isArray(page.rules) || !Array.isArray(page.taken)) fail(`${name}: a page without "by", "rules" or "taken"`);
    delete page.by;
    delete page.rules;
    delete page.taken;
  }
  if (plain.pages.some(page => page.by !== undefined || page.rules !== undefined || page.taken !== undefined)) fail(`${name}: rules are said without --origins`);
  if (JSON.stringify(stripped) !== JSON.stringify(plain)) fail(`${name}: the pages differ with --origins`);

  // ---- which rule made what ----
  // a rule: [file, line, character, mode, kind] and, where the node was
  // processed in a mode that has no rule for it, that mode; written where
  // it says -- the word there is what begins a rule of its kind
  const texts = new Map();
  const word_at = rule => {
    if (!texts.has(rule[0])) texts.set(rule[0], existsSync(join(dir, rule[0])) ? readFileSync(join(dir, rule[0]), 'utf8').split('\n') : null);
    const lines = texts.get(rule[0]);
    return lines && lines[rule[1]] !== undefined ? (/^\(?[^\s()]*/.exec(lines[rule[1]].slice(rule[2])) ?? [''])[0] : null;
  };
  const KINDS = ['element', 'default', 'id', 'root', 'none'];
  const moded_rule = rule => rule && (rule[3] !== '' || rule.length > 5);
  const check_rules = (page, at) => {
    const seen_rules = new Set();
    page.rules.forEach((rule, r) => {
      const [file, line, character, mode, kind, within] = rule;
      rules_said++;
      if (!(rule.length === 5 || (rule.length === 6 && typeof within === 'string' && within !== '' && mode === '')) || typeof file !== 'string' || !Number.isInteger(line) || !Number.isInteger(character) || typeof mode !== 'string' || !KINDS.includes(kind))
        { fail(`${at}: rule ${r} is ${JSON.stringify(rule)}`); return; }
      if (seen_rules.has(JSON.stringify(rule))) fail(`${at}: the rule ${JSON.stringify(rule)} is said twice`);
      seen_rules.add(JSON.stringify(rule));
      if (kind === 'none') { if (file !== '' || line !== 0 || character !== 0) fail(`${at}: no rule, written at ${JSON.stringify(rule)}`); return; }
      const word = word_at(rule);
      if (word === null) { fail(`${at}: the rule ${JSON.stringify(rule)} is in no line of a file that is there`); return; }
      // (the pattern of an element rule -- a name, or a list that begins -- and the word of the others)
      if (kind === 'element' ? !/^(\(|[A-Za-z])/.test(word) || /^\(?(element|default|root|id|mode)$/.test(word) : word !== kind) fail(`${at}: the rule ${JSON.stringify(rule)} stands at "${word}"`);
      const before = texts.get(file)[line].slice(0, character);
      if (kind === 'element' ? !/\(element\s+$/.test(before) : !before.endsWith('(')) fail(`${at}: the rule ${JSON.stringify(rule)} does not stand where a rule of its kind is written ("${before}")`);
    });
    const seen_taken = new Set(), named = new Set();
    page.taken.forEach((one, t) => {
      taken_said++;
      if (!Array.isArray(one) || one.length !== 2 || !(one[0] >= 0 && one[0] < page.rules.length) || !(Number.isInteger(one[1]) && one[1] >= -1 && one[1] < t)) fail(`${at}: entry ${t} of "taken" is ${JSON.stringify(one)}`);
      if (seen_taken.has(one.join())) fail(`${at}: the entry ${JSON.stringify(one)} of "taken" is there twice`);
      seen_taken.add(one.join());
      named.add(one[0]);
    });
    if (named.size !== page.rules.length) fail(`${at}: ${page.rules.length} rules said and ${named.size} of them named by "taken"`);
    // every entry is named by a line, a mark or a run -- or is what one of those was come to from
    const used = new Set([...page.by[0], ...page.by[1], ...page.by[2].map(run => run[2])]);
    for (const t of [...used]) for (let u = t; u >= 0 && page.taken[u]; u = page.taken[u][1]) used.add(u);
    used.delete(-1);
    if (used.size !== page.taken.length) fail(`${at}: ${page.taken.length} entries of "taken" and ${used.size} of them named`);
  };
  // the rules from an entry of a page upwards: [rule, the one it was come to from, ...]
  const chain_of = page => taken => { const out = []; for (let t = taken; t >= 0; t = page.taken[t][1]) out.push(page.rules[page.taken[t][0]]); return out; };
  // by element: the chains its lines, its marks and its runs say (for `rules`)
  const by_line = new Map(), by_mark = new Map(), by_run = new Map(), by_moded = new Map();
  const head_runs = new Map();
  let head_line = null;
  doc.pages.forEach((page, p) => {
    const at = `${name} page ${p + 1}`;
    if (!Array.isArray(page.by) || page.by.length !== 3 || !Array.isArray(page.rules) || !Array.isArray(page.taken)) return;
    check_rules(page, at);
    const chain = chain_of(page);
    const note = (map, element, taken) => { if (!map.has(element)) map.set(element, []); map.get(element).push(chain(taken)); };
    const [of_lines, of_marks, of_runs] = page.by;
    const valid = t => Number.isInteger(t) && t >= -1 && t < page.taken.length;
    if (of_lines.length !== page.lines.length || !of_lines.every(valid)) fail(`${at}: ${of_lines.length} rules for ${page.lines.length} lines`);
    if (of_marks.length !== page.marks.length || !of_marks.every(valid)) fail(`${at}: ${of_marks.length} rules for ${page.marks.length} marks`);
    const own = new Map();
    let before = [-1, -1];
    for (const one of of_runs) {
      const [l, r, t] = one;
      runs_by++;
      if (one.length !== 3 || !page.lines[l] || !page.lines[l][5][r] || !valid(t) || t < 0 || t === of_lines[l] || page.lines[l][5][r][5] < 0) { fail(`${at}: a run says ${JSON.stringify(one)} of its rule`); continue; }
      if (l < before[0] || (l === before[0] && r <= before[1])) fail(`${at}: the run ${JSON.stringify(one)} comes behind one behind it`);
      before = [l, r];
      own.set(l + ':' + r, t);
    }
    page.lines.forEach((line, l) => {
      const t = of_lines[l];
      // a paragraph made in a mode is made by a rule taken in a mode
      if (line[8] !== undefined && !(t >= 0 && moded_rule(chain(t)[0]))) fail(`${at} line ${l + 1}: of a paragraph made in a mode, and its rule is ${JSON.stringify(t >= 0 ? chain(t)[0] : null)}`);
      if (line[6] >= 0 && t < 0) fail(`${at} line ${l + 1}: the paragraph of element ${line[6]} says no rule`);
      if (line[6] >= 0) note(by_line, line[6], t);
      if (line[8] !== undefined) note(by_moded, line[8], t);
      if (line[7] === 1 && head_line === null) head_line = chain(t);
      line[5].forEach((run, r) => {
        if (run[5] < 0) return;
        const taken = own.get(l + ':' + r) ?? t;
        // text of the document is set under a rule, and text set in a mode by one taken in a mode
        if (taken < 0) fail(`${at} line ${l + 1}: the run ${JSON.stringify(run)} says no rule`);
        else if ((name === 'all' || name === 'rules') && (run[7] === 1) !== !!moded_rule(chain(taken)[0])) fail(`${at} line ${l + 1}: the run ${JSON.stringify(run)} is set by ${JSON.stringify(chain(taken)[0])}`);
        if (taken >= 0) note(line[7] === 1 ? head_runs : by_run, run[5], taken);
      });
    });
    page.marks.forEach((mark, m) => {
      if (of_marks[m] < 0) fail(`${at}: the mark of element ${mark[0]} says no rule`);
      else note(by_mark, mark[0], of_marks[m]);
    });
  });
  if (name === 'rules') {
    // what a chain reads as: the word each rule stands at, with its mode and its kind where they say more
    const said = c => c.map(rule => rule[4] === 'none' ? 'none' : `${word_at(rule)}${rule[3] ? '@' + rule[3] : ''}${rule[5] ? ' in ' + rule[5] : ''}${rule[4] !== 'element' ? ' ' + rule[4] : ''}`).join(' < ');
    const element = (n, k = 0) => names.map((nm, e) => nm === n ? e : -1).filter(e => e >= 0)[k];
    const all_say = (what, map, e, expected) => {
      const got = [...new Set((map.get(e) ?? []).map(said))];
      if (got.length !== 1 || got[0] !== expected) fail(`rules: ${what} of ${names[e]} ${e} ${got.length ? 'says ' + got.join(' | ') : 'says nothing'}, not ${expected}`);
    };
    const DOC = 'doc < root root';
    // the head of the pages: made by the rule of the document, the title in it by a rule of a mode that rule asked for,
    // the emphasis in the title by the rule of the initial mode the mode goes on to
    if (!head_line || said(head_line) !== DOC) fail(`rules: the head of the pages says ${head_line ? said(head_line) : 'nothing'}`);
    all_say('the text in the head', head_runs, element('title'), `title@head < ${DOC}`);
    all_say('the text in the head', head_runs, element('em', 0), `em in head < title@head < ${DOC}`);
    // the title where it stands: its own rule, and so its mark
    all_say('the lines', by_line, element('title'), `title < ${DOC}`);
    all_say('the mark', by_mark, element('title'), `title < ${DOC}`);
    all_say('the text', by_run, element('em', 0), `em < title < ${DOC}`);
    // the rule of an ID
    all_say('the lines', by_line, element('intro'), `id id < ${DOC}`);
    all_say('the mark', by_mark, element('intro'), `id id < ${DOC}`);
    // a rule that goes on to the next one that matches
    all_say('the lines', by_line, element('p', 0), `p < (sec < sec < ${DOC}`);
    all_say('the mark', by_mark, element('p', 0), `(sec < sec < ${DOC}`);
    all_say('the text', by_run, element('em', 1), `em < p < (sec < sec < ${DOC}`);
    // the first paragraph of an item, in the paragraph the rule of the item made: by the default rule of a mode
    if (by_line.has(element('p', 1))) fail('rules: the first paragraph of the item has a paragraph of its own');
    all_say('the line made in a mode', by_moded, element('p', 1), `default@first default < item < list < ${DOC}`);
    all_say('the text', by_run, element('em', 2), `default@first default < default@first default < item < list < ${DOC}`);
    all_say('the lines', by_line, element('p', 2), `p < item < list < ${DOC}`);
    // the cells: their paragraphs are made by the rule of their row, and no rule is taken for a cell
    for (const k of [0, 1]) {
      all_say('the lines', by_line, element('c', k), `r < tbl < ${DOC}`);
      all_say('the mark', by_mark, element('c', k), `r < tbl < ${DOC}`);
    }
    all_say('the text', by_run, element('em', 3), `em < r < tbl < ${DOC}`);
    // no rule: the children are processed, and the text stands in what the rule around made
    all_say('the mark', by_mark, element('odd'), `none < ${DOC}`);
    all_say('the text', by_run, element('odd'), `none < ${DOC}`);
    all_say('the text', by_run, element('em', 4), `em < none < ${DOC}`);
  }
  if (name === 'all') {
    // the head of the pages is the title set by the rule of a mode, come to from the rule of the document
    const head = [...head_runs.values()].flat();
    if (head.length === 0 || head.some(c => c[0][3] !== 'head' || c.length !== 3)) fail(`all: the head of the pages is set by ${JSON.stringify(head[0])}`);
    // an emphasis in an emphasis: the same rule, come to from itself
    if (![...by_run.values()].flat().some(c => c.length > 1 && c[0] === c[1])) fail('all: no text says a rule come to from itself');
    // a page says its own rules: the second page names fewer than the first, and by other numbers
    if (!(doc.pages.length > 1 && doc.pages[1].rules.length < doc.pages[0].rules.length && doc.pages[1].rules.length > 0)) fail(`all: the pages say ${doc.pages.map(page => page.rules.length).join(', ')} rules`);
  }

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
      // ... and the mark of a paragraph that set nothing says it of the
      // line that paragraph would have: those three, and how high that
      // line would be -- its baseline in it, and no line of the page is
      // that paragraph's
      // (and with an eleventh, 1, that this line has no room on the page:
      // only under the last line of a page, in origins/ends.sgml)
      if (mark.length === 11 && (mark[10] !== 1 || name !== 'ends' || page.lines.some(l => l[1] + l[3] > mark[2] + 1)))
        fail(`${at}: the mark of element ${element} says ${JSON.stringify(mark.slice(6))}, a line without room, on a page whose lines end at ${Math.max(...page.lines.map(l => l[1] + l[3]))}`);
      if (mark.length === 10 || mark.length === 11) {
        const high = mark[9], my = mark[2];
        if (paragraph !== 1 || within !== 0 || !(Number.isInteger(size) && size > 0) || ![0, 1, 2, 3].includes(how)
          || !(Number.isInteger(high) && high >= size) || !(Number.isInteger(base) && base > my && base <= my + high)
          || page.lines.some(l => l[6] === element))
          fail(`${at}: the mark of element ${element}, a paragraph that set nothing, says ${JSON.stringify(mark.slice(6))} of how it would set its text`);
        else {
          said_empty++;
          // (as a line of a paragraph of its kind has it, where the page has one)
          const like = page.lines.find(l => l[6] >= 0 && l[6] !== element && names[l[6]] === names[element] && l[5].length > 0 && l[7] !== 1);
          if (like) {
            like_seen++;
            if (like[3] !== high || like[4] - like[1] !== base - my) fail(`${at}: the mark of the empty ${names[element]} says a line ${high} high with its baseline ${base - my} down, and a line of a ${names[element]} is ${like[3]} high with it ${like[4] - like[1]} down`);
          }
        }
      } else if (mark.length !== 6) {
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
  if (name === 'held') {
    // What sets nothing at the end of an area that is filled by itself --
    // an included-container-area, the region of a port that is not the
    // principal one -- is marked in that area, once, under its last line:
    // nothing of the area is set behind it that could take the mark (the
    // marks were dropped, and the page said nothing of the elements).
    const page = doc.pages[0];
    const mark_of = e => page.marks.filter(m => m[0] === e);
    const line_of = e => page.lines.find(l => l[6] === e);
    for (const holder of ['side', 'box']) {
      const at = names.indexOf(holder), filled = line_of(at + 1);
      if (doc.pages.length !== 1 || !filled || names.slice(at + 1, at + 4).join(' ') !== 'p p a') { fail(`held: the ${holder} is not a line and two elements that set nothing on one page`); continue; }
      for (const e of [at + 2, at + 3]) {
        const marks = mark_of(e);
        // (under the line of the area, at its left edge, and not as far
        // down as the line behind the area)
        if (marks.length !== 1 || marks[0][1] !== filled[0] || marks[0][2] < filled[1] + filled[3] || marks[0][2] > filled[1] + filled[3] + 13000)
          fail(`held: element ${e} (${names[e]}), which sets nothing at the end of the ${holder}, is marked ${JSON.stringify(marks)}; the line of the ${holder} is ${JSON.stringify(filled.slice(0, 5))}`);
        else if ((names[e] === 'p') !== (marks[0].length === 10)) fail(`held: the mark of element ${e} (${names[e]}) says ${JSON.stringify(marks[0].slice(6))}`);
        else held_marked++;
      }
    }
  }
  if (name === 'ends') {
    // What sets nothing at the end of a page sequence -- a paragraph
    // without content, an element whose rule makes nothing -- is marked
    // all the same, once, on the last page of its sequence; and a rule
    // of no length is no ink.
    for (let element = 0; element < elements.length; element++)
      if (marked.get(element) !== 1) fail(`ends: element ${element} (${names[element]}) is marked ${marked.get(element) || 0} times`);
    const page_of = e => doc.pages.findIndex(page => page.marks.some(m => m[0] === e));
    const mark_of = e => doc.pages.flatMap(page => page.marks).find(m => m[0] === e);
    const chapters = names.map((n, e) => n === 'ch' ? e : -1).filter(e => e >= 0);
    // (a chapter a page, but the last: two)
    const first = chapters.map(page_of), last = chapters.map((ch, k) => (first[k + 1] ?? doc.pages.length) - 1);
    if (chapters.length !== 4 || doc.pages.length !== 5 || first.join(' ') !== '0 1 2 3') fail(`ends: ${chapters.length} chapters on ${doc.pages.length} pages, beginning on ${first.map(p => p + 1)}`);
    chapters.forEach((ch, k) => {
      const end = chapters[k + 1] ?? elements.length;
      for (let e = ch; e < end; e++) {
        // what sets nothing behind the last text of the chapter: on its last page
        const trails = elements.slice(e, end).every(own => own.length === 0);
        const on = page_of(e);
        if (on < first[k] || on > last[k] || (trails && on !== last[k])) fail(`ends: element ${e} (${names[e]}) of chapter ${k + 1}, pages ${first[k] + 1} to ${last[k] + 1}, is marked on page ${on + 1}`);
        else ends_marked++;
      }
    });
    const bare = elements.map((own, e) => names[e] === 'p' && own.length === 0 ? e : -1).filter(e => e >= 0);
    // The paragraphs without content of the first two chapters have room
    // for their line, and say it; the one of the third stands behind ten
    // lines that fill the page: it is marked on that page -- a paragraph
    // without content makes no page --, under its last line, and says that
    // its line has no room there. The fourth chapter is the third with a
    // letter in that paragraph: its line is the first of the next page.
    if (bare.length !== 3) fail(`ends: ${bare.length} paragraphs without content`);
    bare.forEach((e, k) => {
      const mark = mark_of(e), page = doc.pages[page_of(e)];
      if (mark?.length !== (k < 2 ? 10 : 11)) fail(`ends: the mark of the paragraph without content ${e} says ${JSON.stringify(mark?.slice(6))}`);
      else if (k === 2) {
        const under = Math.max(...page.lines.map(l => l[1] + l[3]));
        if (page_of(e) !== last[2] || first[2] !== last[2] || page.lines.length !== 10 || mark[2] < under || mark[2] + mark[9] <= page.height - 28346 || mark[2] > page.height - 28346)
          fail(`ends: the paragraph without content behind a full page is marked at ${mark[2]} on page ${page_of(e) + 1}, whose ${page.lines.length} lines end at ${under}`);
        else no_room++;
      }
    });
    const typed = doc.pages[last[3]];
    if (last[3] !== first[3] + 1 || typed.lines.length !== 1 || typed.lines[0][1] !== 28346 || doc.pages[first[3]].lines.length !== 10)
      fail(`ends: with a letter in it the paragraph behind a full page is on page ${last[3] + 1} of ${first[3] + 1}..., ${JSON.stringify(typed.lines.map(l => l.slice(0, 4)))}`);
    const specks = doc.pages.flatMap(page => page.ops).filter(op => op[0] === 'line' && op[1] === op[3] && op[2] === op[4]);
    if (specks.length > 0) fail(`ends: a rule of no length is drawn: ${JSON.stringify(specks[0])}`);
  }
  if (name === 'wraps') {
    // Lines kept as they are and broken (lines: 'asis-wrap): a line that
    // was broken -- its last character of the document is not followed by
    // a line end there -- has asis-wrap-char at its end where the
    // paragraph says one, a text of the stylesheet's and no character of
    // the document; the line behind it begins asis-wrap-indent in. A line
    // that ends as the document has it ended has neither, nor has a
    // paragraph that says neither. (The five listings: nothing said, the
    // indent, the character, both, and both in the cell of a table.)
    const listings = names.map((n, e) => n === 'pre' ? e : -1).filter(e => e >= 0);
    if (listings.length !== 5) fail(`wraps: ${listings.length} listings`);
    listings.forEach((pre, k) => {
      const indented = k === 1 || k >= 3, charred = k >= 2;
      const lines = doc.pages.flatMap(page => page.lines.filter(l => l[6] === pre).map(l => ({ l, page })));
      const left = Math.min(...lines.map(({ l }) => l[0]));
      let broken_before = false;
      lines.forEach(({ l, page }, i) => {
        const of_document = l[5].filter(r => r[5] >= 0), end = of_document[of_document.length - 1];
        const others = l[5].filter(r => r[5] < 0 && r[2] >= 0);
        const glyph = others.filter(r => page.ops[r[2]][6] === '\\' && r === l[5][l[5].length - 1]);
        if (others.length !== glyph.length) fail(`wraps: line ${i + 1} of listing ${k + 1} has text that is not the document's: ${JSON.stringify(others.map(r => page.ops[r[2]][6]))}`);
        if (l[0] !== left + (indented && broken_before ? 12000 : 0)) fail(`wraps: line ${i + 1} of listing ${k + 1} begins at ${l[0]}, the listing at ${left}, behind a line that was ${broken_before ? '' : 'not '}broken`);
        if (indented && broken_before) wrap_indents++;
        // (a line that ends with the end of the emphasis is not asked how it ends)
        const behind = end ? elements[end[5]][end[6] + end[4]] : undefined;
        if (!end || (end[5] !== pre && behind === undefined)) { broken_before = glyph.length > 0 || (i + 1 < lines.length && lines[i + 1].l[0] > left); return; }
        const broken = i + 1 < lines.length && behind !== undefined && behind !== 0x0A && behind !== 0x0D;
        if (charred ? glyph.length !== (broken ? 1 : 0) : glyph.length !== 0) fail(`wraps: line ${i + 1} of listing ${k + 1}, ${broken ? 'broken' : 'ended as the document has it'}, has ${glyph.length} characters of the stylesheet at its end`);
        if (glyph.length > 0) {
          wrap_glyphs++;
          const g = glyph[0];
          if (g[0] + g[1] > l[0] + l[2] + 1 || g[0] < end[0] + end[1] - 1 || l[0] + l[2] > page.width - 28346 + 1) fail(`wraps: the character at the end of line ${i + 1} of listing ${k + 1} is at ${g[0]}, the text ends at ${end[0] + end[1]} and the line at ${l[0] + l[2]}`);
        }
        broken_before = broken;
      });
    });
  }
  if (name === 'names') {
    // A long name in running text. A line that ends in a word -- the
    // character of the document behind its last one is no white space,
    // and its last one is none a line may end behind -- has the
    // stylesheet's character at its end where its text says one
    // (word-wrap-char: the not sign of the names, the plus of a
    // paragraph): a run of no element, the last of the line and within
    // what the line says it is wide; and nothing else on these pages is
    // text of the stylesheet's. A line that ends behind one of - _ / . :
    // in a name (break-after-chars) has nothing put in. No line of a
    // paragraph reaches over its edge: the page less its margins of 10 mm
    // and the end indent of 20 mm.
    const WHITE = new Set([0x20, 0x09, 0x0A, 0x0D]);
    const PLACES = new Set([...'-_/.:(,=;'].map(c => c.codePointAt(0)));
    for (const page of doc.pages) {
      page.lines.forEach((l, i) => {
        const of_document = l[5].filter(r => r[5] >= 0 && r[2] >= 0), end = of_document[of_document.length - 1];
        const others = l[5].filter(r => r[5] < 0 && r[2] >= 0);
        const glyph = others.filter(r => (page.ops[r[2]][6] === '\u00ac' || page.ops[r[2]][6] === '+') && r === l[5][l[5].length - 1]);
        if (others.length !== glyph.length || glyph.length > 1) fail(`names: a line has text that is not the document's and not the character at its end: ${JSON.stringify(others.map(r => page.ops[r[2]][6]))}`);
        if (names[l[6]] === 'p' && l[0] + l[2] > page.width - 85039 + 1) fail(`names: a line of a paragraph begins at ${l[0]} and is ${l[2]} wide, over its edge at ${page.width - 85039}`);
        if (!end) return;
        const text = elements[end[5]], last = text[end[6] + end[4] - 1], behind = text[end[6] + end[4]];
        if (glyph.length > 0) {
          word_glyphs++;
          const g = glyph[0];
          if (g[0] + g[1] > l[0] + l[2] + 1 || g[0] < end[0] + end[1] - 1) fail(`names: the character at the end of a line is at ${g[0]}, the text ends at ${end[0] + end[1]} and the line at ${l[0] + l[2]}`);
          // (a part that ends with its element: the word goes on in another)
          if (behind !== undefined && WHITE.has(behind)) fail(`names: a line that ends at a blank has the character of a word that is parted: ${JSON.stringify(String.fromCodePoint(...text.slice(end[6], end[6] + end[4])))}`);
          if (names[end[5]] === 'name' || names[end[5]] === 'plain') fail(`names: a line that ends in a text without word-wrap-char has a character at its end`);
        } else if (behind !== undefined && !WHITE.has(behind) && PLACES.has(last) && (names[end[5]] === 'name' || names[end[5]] === 'code'))
          name_places++;
        // (... and one that ends before a point of break-before-chars)
        else if (behind === 0x2E && names[end[5]] === 'code' && /[A-Za-z0-9]/.test(String.fromCodePoint(last)))
          before_places++;
      });
    }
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
  if (name === 'spaces') {
    // A blank between two characters that are no white space is set,
    // once, whatever the two are -- a zero width space before it is none
    // of the blank's kind, and no run of white space with it; and the
    // zero width space has its own place. (The fifth paragraph has the
    // blank in one text and the zero width space in the next.)
    const WHITE = new Set([0x20, 0x09, 0x0A, 0x0D]);
    let blanks = 0, beside = 0;
    elements.forEach((own, element) => own.forEach((c, offset) => {
      const n = set.get(element + ':' + offset) || 0;
      if (c === 0x200B && n !== 1) fail(`spaces: the zero width space at ${offset} of element ${element} has ${n} places`);
      if (c !== 0x20 || offset === 0 || offset === own.length - 1 || WHITE.has(own[offset - 1]) || WHITE.has(own[offset + 1])) return;
      blanks++;
      if (own[offset - 1] === 0x200B || own[offset + 1] === 0x200B) beside++;
      if (n !== 1) fail(`spaces: the blank at ${offset} of element ${element} (${names[element]}), between U+${own[offset - 1].toString(16)} and U+${own[offset + 1].toString(16)}, has ${n} places`);
    }));
    if (blanks < 10 || beside < 4) fail(`spaces: ${blanks} blanks between two characters, ${beside} of them beside a zero width space`);
    // "zero width" is as wide with a zero width space before or behind
    // its blank, and wider by a blank with one between two blanks
    const widths = doc.pages[0].lines.filter(line => line[6] >= 1 && line[6] <= 4).map(line => line[5].reduce((end, r) => Math.max(end, r[0] + r[1]), 0) - line[0]);
    if (widths.length !== 4 || widths[1] !== widths[0] || widths[2] !== widths[0] || !(widths[3] > widths[0])) fail(`spaces: the four lines of "zero width" are ${widths.join(', ')} wide`);
    // An area in a line is a box: a run of no characters and no element,
    // as wide as the area, in the line of the paragraph it stands in --
    // and what the area holds is lines of its own, of the paragraph made
    // in it, every character once.
    const box = names.indexOf('box'), holder = box - 1;
    const boxes = doc.pages.flatMap(page => page.lines).filter(line => line[6] === holder).flatMap(line => line[5]).filter(r => r[2] === -1 && r[4] === 0);
    if (boxes.length !== 1 || boxes[0][5] !== -1 || boxes[0][6] !== 0 || boxes[0][1] !== 70866) fail(`spaces: the area in a line is said as ${JSON.stringify(boxes)}, not as one run of no characters 70866 wide`);
    const inside = doc.pages.flatMap(page => page.lines).filter(line => line[5].some(r => r[5] === box));
    if (inside.length !== 1 || !(inside[0][0] >= boxes[0]?.[0] && inside[0][0] + inside[0][2] <= boxes[0]?.[0] + boxes[0]?.[1] + 1)) fail(`spaces: the text of the area in a line stands in ${inside.length} lines, at ${JSON.stringify(inside.map(line => line.slice(0, 4)))}, and its box at ${JSON.stringify(boxes[0]?.slice(0, 2))}`);
    elements.forEach((own, element) => own.forEach((c, offset) => {
      const n = set.get(element + ':' + offset) || 0;
      if (!SPACE.has(c) ? n !== 1 : n > 1) fail(`spaces: character ${offset} of element ${element} (U+${c.toString(16)}) is set ${n} times`);
    }));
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
if (wrap_glyphs < 12 || wrap_indents < 12) { console.log(`dazzle-origins: FAIL ${wrap_glyphs} lines of a listing with the stylesheet's character at their end, ${wrap_indents} indented behind a line that was broken`); process.exit(1); }
if (word_glyphs < 19 || name_places < 30 || before_places < 3) { console.log(`dazzle-origins: FAIL ${word_glyphs} lines that end in a word with the stylesheet's character behind it, ${name_places} lines that end behind a character a name may be broken behind, ${before_places} before one`); process.exit(1); }
if (no_room !== 1) { console.log(`dazzle-origins: FAIL ${no_room} paragraphs without content say that their line has no room on their page`); process.exit(1); }
if (held_marked !== 4) { console.log(`dazzle-origins: FAIL ${held_marked} of 4 elements that set nothing at the end of an area filled by itself are marked in it`); process.exit(1); }
if (ends_marked === 0) { console.log('dazzle-origins: FAIL nothing is marked at the end of a page sequence'); process.exit(1); }
if (said_empty === 0 || like_seen === 0) { console.log(`dazzle-origins: FAIL ${said_empty} marks of paragraphs that set nothing say how they would set their text, ${like_seen} of them beside a line of a paragraph like them`); process.exit(1); }
console.log(`dazzle-origins: PASS (${DOCUMENTS.length} documents, ${total_lines} lines, ${moded_lines} of them of a paragraph made in a mode, ${total_runs} runs, ${total_characters} characters of the documents at their place; ${said_how} marks in a line say how their element sets its text, ${said_empty} marks of paragraphs that set nothing how they would, as a line of a paragraph like them has it (${like_seen}); ${ends_marked} elements marked on the last page of their page sequence, what sets nothing at its end among them, ${no_room} paragraph without content behind a full page marked there and saying that its line has no room; ${held_marked} elements that set nothing at the end of an included-container-area and of a port's region marked in it; ${wrap_glyphs} lines of a listing that were broken with the stylesheet's character at their end, no character of the document, and ${wrap_indents} lines indented behind one that was broken; ${word_glyphs} lines that end in a word parted for its width with the stylesheet's character at their end, ${name_places} that end behind a character a name may be broken behind and ${before_places} before one, with nothing put in; ${note_parts} parts of footnotes at the foot of their pages, ${parted} footnotes in two; ${rules_said} rules said by the pages that name them, come to in ${taken_said} ways, ${runs_by} runs set by another rule than their line's)`);
