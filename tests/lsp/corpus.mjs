// The language server on stylesheets the engine's verdict is known of: it may
// call nothing an error that the engine sets without a message.
//
//   node corpus.mjs <dssslls> <examples directory> [<main file of a large stylesheet>]
//
// The examples of the book: each directory holds stylesheets, the commands
// that were run with them and what the engine said (expected/*.err). A
// stylesheet the server finds an error in must be one the engine complained
// about. The large stylesheet (the DocBook print stylesheets where they lie
// beside the book; they are not in the repository) must have no error and no
// warning at all, in any of its files; there the times are taken too: the
// whole specification opened, and a key typed into its largest file.

import { Client, uri, applied } from './client.mjs';
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, basename, dirname } from 'node:path';

const [program, examples, large] = process.argv.slice(2);
const failed = [];
const said = [];

// ---- the examples of the book -------------------------------------------------
if (existsSync(examples)) {
  let sheets = 0, both = 0, engineOnly = 0, clean = 0;
  for (const name of readdirSync(examples).sort()) {
    const dir = join(examples, name);
    if (!statSync(dir).isDirectory()) continue;
    // what the engine said of which stylesheet, in any run of the directory
    let complaints = '';
    const expected = join(dir, 'expected');
    if (existsSync(expected)) for (const f of readdirSync(expected)) if (f.endsWith('.err')) complaints += readFileSync(join(expected, f), 'utf8');
    const c = new Client(program);
    await c.start(dir);
    const files = readdirSync(dir).filter(f => f.endsWith('.dsl')).sort();
    for (const f of files) c.open(join(dir, f), readFileSync(join(dir, f), 'utf8'));
    for (const f of files) {
      const errors = (await c.problemsOf(join(dir, f))).filter(d => d.severity === 1);
      const engine = new RegExp(`(^|[:/])${f.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}:\\d+:\\d+:E:`, 'm').test(complaints);
      sheets++;
      if (errors.length && engine) both++;
      else if (engine) engineOnly++;
      else if (errors.length) failed.push(`${name}/${f}:${errors[0].range.start.line + 1}: ${errors[0].code}: ${errors[0].message} -- and the engine set this stylesheet without an error`);
      else clean++;
    }
    await c.stop();
  }
  said.push(`${sheets} stylesheets of the book's examples: ${clean} without an error for the engine and for the server, ${both} with one for both, ${engineOnly} with one only the engine finds when it runs, none with one only the server finds`);
} else said.push('SKIPPED the examples of the book (no ' + examples + ')');

// ---- a large stylesheet --------------------------------------------------------
if (large && existsSync(large)) {
  const top = dirname(dirname(large));
  const files = [];
  const walk = d => { for (const n of readdirSync(d)) { const p = join(d, n); if (statSync(p).isDirectory()) walk(p); else if (n.endsWith('.dsl')) files.push(p); } };
  walk(top);
  const c = new Client(program);
  await c.start(top);
  const text = Object.fromEntries(files.map(f => [f, readFileSync(f, 'utf8')]));
  let t = performance.now();
  c.open(large, text[large]);
  await c.problemsOf(large);
  const opened = performance.now() - t;
  for (const f of files) if (f !== large) c.open(f, text[f]);
  // a warning that is true of these stylesheets is counted by its code:
  // without an encoding the engine does stop at a character beyond ASCII
  const TRUE = ['non-ascii'];
  let errors = 0, warnings = 0, hints = 0;
  const counted = {};
  for (const f of files) for (const d of await c.problemsOf(f)) {
    if (d.severity === 1) { if (errors++ < 8) failed.push(`${f.slice(top.length + 1)}:${d.range.start.line + 1}: ${d.code}: ${d.message}`); }
    else if (d.severity === 2 && TRUE.includes(d.code)) counted[d.code] = (counted[d.code] || 0) + 1;
    else if (d.severity === 2) { if (warnings++ < 8) failed.push(`${f.slice(top.length + 1)}:${d.range.start.line + 1}: warning ${d.code}: ${d.message}`); }
    else hints++;
  }
  const truly = Object.entries(counted).map(([code, n]) => `${n} ${code}`).join(', ');
  // a name of one file found in another
  const title = files.find(f => f.endsWith('print/dbblock.dsl'));
  let across = '';
  if (title) {
    const at = text[title].indexOf('($paragraph$)');
    const before = text[title].slice(0, at + 3);
    const where = await c.request('textDocument/definition', { textDocument: { uri: uri(title) }, position: { line: before.split('\n').length - 1, character: before.length - before.lastIndexOf('\n') - 1 } });
    if (at < 0 || where.length !== 1 || where[0].uri === uri(title)) failed.push('the definition of a name of another file: ' + JSON.stringify(where));
    else across = `, a definition found in ${basename(where[0].uri)}`;
  }
  // the indentation changes no token and comes to rest
  let moved = 0;
  for (const f of files) {
    const edits = await c.request('textDocument/formatting', { textDocument: { uri: uri(f) }, options: { tabSize: 2, insertSpaces: true } });
    const after = applied(text[f], edits);
    if (after.split('\n').map(l => l.trimStart()).join('\n') !== text[f].split('\n').map(l => l.trimStart()).join('\n')) failed.push(`${f.slice(top.length + 1)}: formatting changed more than the white space lines begin with`);
    moved += edits.length;
  }
  // a key in the largest file: a space typed at the end of a line and taken away again
  const largest = files.filter(f => (c.problems.get(uri(f)) || []).every(d => d.severity > 2)).sort((a, b) => text[b].length - text[a].length)[0];
  const lines = text[largest].split('\n');
  const line = lines.findIndex((l, i) => i > lines.length / 2 && l.startsWith('(define '));
  const times = [];
  let version = 1;
  for (let i = 0; i < 40; i++) {
    const published = c.published.get(uri(largest)) || 0;
    t = performance.now();
    if (i % 2 === 0) c.change(largest, ++version, [line, lines[line].length, line, lines[line].length, ' ']);
    else c.change(largest, ++version, [line, lines[line].length, line, lines[line].length + 1, '']);
    await c.problemsOf(largest);
    times.push(performance.now() - t);
    if ((c.published.get(uri(largest)) || 0) === published) failed.push('a key was not answered with the problems of its file');
  }
  times.sort((a, b) => a - b);
  // and one in the middle of a name: what the key leaves is told at once
  c.change(largest, ++version, [line, 9, line, 9, 'x']);
  const broken = await c.problemsOf(largest);
  c.change(largest, ++version, [line, 9, line, 10, '']);
  const mended = await c.problemsOf(largest);
  if (mended.some(d => d.severity < 3)) failed.push('the largest file after a key and its undo: ' + JSON.stringify(mended.filter(d => d.severity < 3).slice(0, 2)));
  await c.stop();
  if (opened > 2000) failed.push(`the specification took ${opened.toFixed(0)} ms to open`);
  if (times[20] > 250) failed.push(`a key took ${times[20].toFixed(0)} ms`);
  said.push(`a large stylesheet: its main file opened and the specification judged in ${opened.toFixed(0)} ms, then the ${files.length} stylesheet files of its directories open, no error in any of them and no warning but what is true of them (${truly || 'none'}; ${hints} hints)${across}; ${moved} lines indented otherwise and no token changed; a key in its largest file (${basename(largest)}, ${(text[largest].length / 1024).toFixed(0)} KB) answered with that file's problems in ${times[20].toFixed(1)} ms (median of 40, the slowest ${times[39].toFixed(1)} ms) with all of them open and each judged again`);
} else said.push('SKIPPED the large stylesheet (none given)');

if (failed.length) {
  console.log(`dssslls-corpus: FAIL (${failed.length})`);
  for (const f of failed) console.log('  ' + f.slice(0, 400));
  process.exit(1);
}
console.log(`dssslls-corpus: PASS (${said.join('; ')})`);
