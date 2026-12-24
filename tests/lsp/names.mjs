// The language server and the file names of Windows: a drive in a uri, in
// either of the spellings editors write it, backslashes in the settings, a
// server before a path -- and line ends of two characters.
//
//   node names.mjs <dssslls> <data directory> <scratch directory> [dazzle [xml.dcl]]
//
// On Windows the files lie where the scratch directory is and the names are
// that system's own; with an engine it is started as well, through cmd.exe.
// On every other system the server is told that file names are those of
// MS-DOS (SP_FILENAMES=msdos, the parser's own switch) and is started in a
// directory that holds one called `c:` -- a relative name there, so that
// c:/work/main.dsl is read from the disk: everything but the system itself
// is the same. The data is copied; nothing is written into the tree.

import { Client, place, applied } from './client.mjs';
import { readFileSync, writeFileSync, cpSync, existsSync, mkdirSync } from 'node:fs';
import { join, resolve } from 'node:path';

const [program, data, scratch, engine, declaration] = process.argv.slice(2);
const windows = process.platform === 'win32';
mkdirSync(scratch, { recursive: true });
// the directory of the files, as a path with slashes that begins with a drive
const disk = windows ? resolve(scratch) : join(resolve(scratch), 'c:', 'work');
const work = windows ? disk.replace(/\\/g, '/') : 'c:/work';
mkdirSync(disk, { recursive: true });
cpSync(data, disk, { recursive: true });
const text = name => readFileSync(join(disk, name), 'utf8');

// the two spellings of a uri with a drive: the letter small and the colon
// escaped, and the letter capital and the colon plain
const small = name => `file:///${work[0].toLowerCase()}%3A${encodeURI(work.slice(2))}${name ? '/' + name : ''}`;
const capital = name => `file:///${work[0].toUpperCase()}:${encodeURI(work.slice(2))}${name ? '/' + name : ''}`;
const backslashed = name => (work[0].toUpperCase() + work.slice(1) + '/' + name).replace(/\//g, '\\');

let checks = 0;
const failed = [];
function check(name, ok, detail) {
  checks++;
  if (!ok) failed.push(name + (detail !== undefined ? ': ' + (typeof detail === 'string' ? detail : JSON.stringify(detail)) : ''));
}

const c = new Client(resolve(program), [], windows ? {} : { cwd: resolve(scratch), env: { ...process.env, SP_FILENAMES: 'msdos' } });
// what the server said of a uri, after everything sent so far was read
const problems = async uri => { await c.request('workspace/symbol', { query: '\u0000' }); return c.problems.get(uri); };
const open = (uri, content) => c.notify('textDocument/didOpen', { textDocument: { uri, languageId: 'dsssl', version: 1, text: content } });

await c.request('initialize', { processId: process.pid, rootUri: small(''), capabilities: {}, initializationOptions: {} });
c.notify('initialized', {});

// ---- a drive ------------------------------------------------------------------
open(small('main.dsl'), text('main.dsl'));
let found = await problems(small('main.dsl'));
check('a file on a drive: its problems are said under the uri it was opened with, and it has none -- the file its entity names and the one its catalog names were found beside it',
  Array.isArray(found) && found.length === 0, [found, [...c.problems.keys()]]);
const members = await c.request('dsssl/files', { textDocument: { uri: small('main.dsl') } });
check('the files of its specification, each a uri with the drive',
  JSON.stringify(members.slice().sort()) === JSON.stringify([small('lib.dsl'), small('main.dsl'), small('rules.dsl')].sort()), members);

// the other spelling is the same file
open(capital('rules.dsl'), text('rules.dsl'));
found = await problems(small('rules.dsl'));
check('opened with the letter capital and the colon plain, a file is the one the specification has already', Array.isArray(found) && found.length === 0
  && !c.problems.has(capital('rules.dsl')) && (await c.request('dsssl/files', { textDocument: { uri: capital('rules.dsl') } })).length === 3, [found, [...c.problems.keys()]]);
let where = await c.request('textDocument/definition', { textDocument: { uri: capital('rules.dsl') }, position: (([line, character]) => ({ line, character }))(place(text('rules.dsl'), '(heading-size 1)', 3)) });
where = Array.isArray(where) ? where[0] : where;
check('a definition in another file is found there', where && where.uri === small('main.dsl') && where.range.start.line === place(text('main.dsl'), '(define (heading-size', 0)[0], where);

// ---- backslashes in what a user writes ---------------------------------------------
c.notify('workspace/didChangeConfiguration', { settings: { dsssl: { document: backslashed('doc.xml'), stylesheet: backslashed('main.dsl'), declaration: 'xml.dcl', engine: engine || 'dazzle', checkOnSave: false } } });
const at = place(text('main.dsl'), '(element doc', 9);
const offer = (await c.request('textDocument/completion', { textDocument: { uri: small('main.dsl') }, position: { line: at[0], character: at[1] } })).items.map(i => i.label);
check('a document named with backslashes is read: the elements of its document type are offered', offer.slice().sort().join(' ') === 'doc em p title', offer);

// ---- a server before the path --------------------------------------------------------
// (not on Windows itself: the system would go and look for that machine)
if (!windows) {
  open('file://server/share/styles/alone.dsl', '(define x 1)\n(element p (make paragraph font-size: x)\n');
  found = await problems('file://server/share/styles/alone.dsl');
  check('a file on another machine: said under its uri, with the server before the path', Array.isArray(found) && found.length === 1 && found[0].code === 'unclosed', [found, [...c.problems.keys()]]);
}

// ---- line ends of two characters ------------------------------------------------------
// the same text with each kind of line end: the problems at the same places,
// the same lines indented by the same edits
const crooked = '<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">\n' + text('rules.dsl').replace('    font-weight:', '          font-weight:').replace('(with-mode plain', '(with-mode nowhere').replace('  (make paragraph\n    space-before:', '(make paragraph\n space-before:');
const one = small('ends-one.dsl'), two = small('ends-two.dsl');
writeFileSync(join(disk, 'ends-one.dsl'), crooked);
writeFileSync(join(disk, 'ends-two.dsl'), crooked.replace(/\n/g, '\r\n'));
open(one, crooked);
open(two, crooked.replace(/\n/g, '\r\n'));
const of_one = await problems(one), of_two = await problems(two);
check('with line ends of two characters a file has the problems it has with one, at the same places',
  of_one.length > 0 && JSON.stringify(of_one.map(d => [d.code, d.range])) === JSON.stringify(of_two.map(d => [d.code, d.range])), [of_one, of_two]);
const options = { tabSize: 2, insertSpaces: true };
const edits_one = await c.request('textDocument/formatting', { textDocument: { uri: one }, options });
const edits_two = await c.request('textDocument/formatting', { textDocument: { uri: two }, options });
check('... and is indented by the same edits', edits_one.length >= 3 && JSON.stringify(edits_one) === JSON.stringify(edits_two), [edits_one, edits_two]);
check('... which leave every line end as it was', applied(crooked.replace(/\n/g, '\r\n'), edits_two) === applied(crooked, edits_one).replace(/\n/g, '\r\n'));
{
  // a line just begun, in each
  const lines = crooked.split('\n'), line = lines.findIndex(l => l.includes('(process-matching-children'));
  const begun = body => body.split('\n').map((l, i) => i === line ? '\n' + l : l).join('\n');
  c.notify('textDocument/didChange', { textDocument: { uri: one, version: 2 }, contentChanges: [{ text: begun(crooked) }] });
  c.notify('textDocument/didChange', { textDocument: { uri: two, version: 2 }, contentChanges: [{ text: begun(crooked).replace(/\n/g, '\r\n') }] });
  const typed = { position: { line, character: 0 }, ch: '\n', options };
  const a = await c.request('textDocument/onTypeFormatting', { textDocument: { uri: one }, ...typed });
  const b = await c.request('textDocument/onTypeFormatting', { textDocument: { uri: two }, ...typed });
  check('a line just begun is given the same room in both', a.length === 1 && a[0].newText.length > 0 && JSON.stringify(a) === JSON.stringify(b), [a, b]);
  const empty_one = await c.request('textDocument/rangeFormatting', { textDocument: { uri: one }, range: { start: { line, character: 0 }, end: { line, character: 0 } }, options });
  const empty_two = await c.request('textDocument/rangeFormatting', { textDocument: { uri: two }, range: { start: { line, character: 0 }, end: { line, character: 0 } }, options });
  check('an empty line is left empty in both', empty_one.length === 0 && empty_two.length === 0, [empty_one, empty_two]);
}

// ---- the engine, started by the system's own command line (Windows) ----------------------
if (windows && engine) {
  writeFileSync(join(disk, 'xml.dcl'), readFileSync(declaration || join(data, '..', '..', '..', 'upstream', 'pubtext', 'xml.dcl')));
  let said = await c.request('workspace/executeCommand', { command: 'dsssl.check', arguments: [small('main.dsl')] });
  check('the engine started on the document says nothing of a stylesheet that is right', /the engine said nothing/.test(said), said);
  said = await c.request('workspace/executeCommand', { command: 'dsssl.buildFot', arguments: [small('main.dsl')] });
  check('the flow object tree written beside the main file', /written: .*main\.dsl\.fot/.test(said) && existsSync(join(disk, 'main.dsl.fot')) && readFileSync(join(disk, 'main.dsl.fot'), 'utf8').includes('<simple-page-sequence'), said);
  const wrong = text('rules.dsl').replace("font-weight: 'bold", 'font-weight: "bold"');
  writeFileSync(join(disk, 'rules.dsl'), wrong);
  c.notify('textDocument/didChange', { textDocument: { uri: small('rules.dsl'), version: 2 }, contentChanges: [{ text: wrong }] });
  said = await c.request('workspace/executeCommand', { command: 'dsssl.check', arguments: [small('main.dsl')] });
  found = await problems(small('rules.dsl'));
  check('what the engine says of a file on a drive stands at its place in that file', /the engine said one thing/.test(said) && found.length === 1 && found[0].source === 'dazzle'
    && /invalid value for "font-weight" characteristic/.test(found[0].message) && found[0].range.start.line === 4, [said, found]);
}

const code = await c.stop();
check('the server ends with 0', code === 0, code);
if (failed.length) {
  console.log(`dssslls-names: FAIL (${failed.length} of ${checks} checks)`);
  for (const f of failed) console.log('  ' + f.slice(0, 1500));
  process.exit(1);
}
console.log(`dssslls-names: PASS (${checks} checks: a drive in a uri in both spellings, the files of a specification found beside it, backslashes in the settings${windows ? '' : ', a server before a path'}; the problems and the indentation of a text with line ends of two characters${windows ? engine ? '; the engine started through cmd.exe' : '' : '; file names as on Windows by SP_FILENAMES=msdos, on a directory called c:'})`);
