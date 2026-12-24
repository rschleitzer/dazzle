// What the server knows of the language, held against the engine.
//
//   node knowledge.mjs <dssslls> <dazzle> <scratch directory> <xml.dcl>
//
// The server reads the engine's table of identifiers, so most of what it
// knows cannot part from the engine. One thing it works out with the
// engine's predicates in the engine's order: which class takes which
// keyword in a make. That is asked of the engine here for every class and
// every keyword some class has: a stylesheet with a rule for each pair is
// loaded, and the engine says which pairs it does not take.

import { execFileSync, spawnSync } from 'node:child_process';
import { Client } from './client.mjs';
import { writeFileSync, mkdirSync, copyFileSync } from 'node:fs';
import { join } from 'node:path';

const [server, engine, scratch, declaration] = process.argv.slice(2);
mkdirSync(scratch, { recursive: true });
const table = JSON.parse(execFileSync(server, ['--knowledge'], { maxBuffer: 1 << 26 }).toString());
const failed = [];
const names = table.names;
const classes = names.filter(n => n.class);
const procedures = names.filter(n => n.procedure);
const inherited = names.filter(n => n.inherited);
const forms = names.filter(n => n.form);
if (classes.length < 40) failed.push(`only ${classes.length} flow object classes`);
if (procedures.length < 500) failed.push(`only ${procedures.length} procedures`);
if (inherited.length < 150) failed.push(`only ${inherited.length} inherited characteristics`);
if (forms.length < 30) failed.push(`only ${forms.length} forms`);
for (const [name, required, optional, rest] of [['car', 1, 0, false], ['substring', 3, 0, false], ['literal', 0, 0, true], ['number->string', 1, 1, false], ['map', 1, 0, true]]) {
  const p = names.find(n => n.name === name)?.procedure;
  if (!p || p.required !== required || p.optional !== optional || p.rest !== rest) failed.push(`${name}: ${JSON.stringify(p)}`);
}
const size = names.find(n => n.name === 'font-size')?.inherited;
if (!size || size.initial !== '10pt') failed.push(`font-size: ${JSON.stringify(size)}`);

const keywords = [...new Set(classes.flatMap(c => c.class.characteristics))].sort();
const pairs = [];
let sheet = '<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">\n';
for (const c of classes) for (const k of keywords) {
  pairs.push([c, k]);
  sheet += `(element e${pairs.length} (make ${c.name} ${k}: #f))\n`;
}
const dir = join(scratch, 'knowledge');
mkdirSync(dir, { recursive: true });
writeFileSync(join(dir, 'pairs.dsl'), sheet);
writeFileSync(join(dir, 'empty.xml'), '<!DOCTYPE doc [<!ELEMENT doc EMPTY>]>\n<doc/>\n');
copyFileSync(declaration, join(dir, 'xml.dcl'));
const run = spawnSync(engine, ['-t', 'fot', '-o', '/dev/null', '-d', 'pairs.dsl', 'xml.dcl', 'empty.xml'], { cwd: dir, maxBuffer: 1 << 28, env: { ...process.env, SP_ENCODING: 'utf-8' } });
const refused = new Set();
for (const line of run.stderr.toString().split('\n')) {
  const m = /:pairs\.dsl:(\d+):\d+:E: .*is not a valid keyword in a make expression/.exec(line);
  if (m) refused.add(Number(m[1]) - 1);
}
let parted = 0, taken = 0;
pairs.forEach(([c, k], i) => {
  const says = c.class.characteristics.includes(k);
  const takes = !refused.has(i + 1);
  if (takes) taken++;
  if (says !== takes && parted++ < 12) failed.push(`make ${c.name} ${k}: -- the server says ${says ? 'taken' : 'refused'}, the engine ${takes ? 'takes it' : 'refuses it'}`);
});
if (parted > 12) failed.push(`... and ${parted - 12} more pairs`);
if (refused.size === 0) failed.push('the engine refused nothing: ' + run.stderr.toString().slice(0, 300));

// which class takes content: a make of each with one, and the engine says
// of which it takes none
{
  let lines = '<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">\n';
  for (const c of classes) lines += `(element c${c.name.replace(/[^a-z]/g, '')} (make ${c.name} (empty-sosofo)))\n`;
  writeFileSync(join(dir, 'content.dsl'), lines);
  const said = spawnSync(engine, ['-t', 'fot', '-o', '/dev/null', '-d', 'content.dsl', 'xml.dcl', 'empty.xml'], { cwd: dir, maxBuffer: 1 << 26, env: { ...process.env, SP_ENCODING: 'utf-8' } }).stderr.toString();
  const atomic = new Set();
  for (const line of said.split('\n')) {
    const m = /:content\.dsl:(\d+):\d+:E: content expression cannot be specified/.exec(line);
    if (m) atomic.add(classes[Number(m[1]) - 2].name);
  }
  for (const c of classes) if (!!c.class.atomic !== atomic.has(c.name)) failed.push(`make ${c.name} with content: for the server ${c.class.atomic ? 'refused' : 'taken'}, for the engine ${atomic.has(c.name) ? 'refused' : 'taken'}`);
  if (atomic.size === 0) failed.push('the engine refused content nowhere: ' + said.slice(0, 300));
  var atoms = atomic.size;
}

// what may stand at the top of a specification: every form of the language
// and some names that are none, each alone in a stylesheet, for the engine
// and for the server
const client = new Client(server);
await client.start(dir);
let tops = 0, heads = 0;
for (const name of [...forms.map(f => f.name), 'car', 'literal', 'paragraph', 'font-size', 'nothing-of-this-name']) {
  const path = join(dir, `top-${heads++}.dsl`);
  const text = `<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">\n(${name})\n`;
  writeFileSync(path, text);
  // as the engine is started, and with its option -2
  const knows = option => !/unknown top level form/.test(spawnSync(engine, [...option, '-t', 'fot', '-o', '/dev/null', '-d', path, 'xml.dcl', 'empty.xml'],
    { cwd: dir, env: { ...process.env, SP_ENCODING: 'utf-8' } }).stderr.toString());
  const engineSays = knows([]) ? 'a form' : knows(['-2']) ? 'a form with -2' : 'no form';
  client.open(path, text);
  const found = await client.problemsOf(path);
  const serverSays = found.some(d => d.code === 'unknown-form') ? 'no form' : found.some(d => d.code === 'option-2') ? 'a form with -2' : 'a form';
  if (engineSays !== 'no form') tops++;
  if (engineSays !== serverSays) failed.push(`(${name}) at the top: for the server ${serverSays}, for the engine ${engineSays}`);
}
await client.stop();

if (failed.length) {
  console.log(`dssslls-knowledge: FAIL (${failed.length})`);
  for (const f of failed) console.log('  ' + f);
  process.exit(1);
}
console.log(`dssslls-knowledge: PASS (${forms.length} forms, ${procedures.length} procedures, ${classes.length} flow object classes, ${inherited.length} inherited characteristics, ${table.symbols.length} symbols, ${table.characters.length} named characters read from the engine; ${pairs.length} pairs of a class and a keyword asked of the engine, ${taken} taken, as the server says; ${atoms} classes that take no content, as the server says; ${heads} first words of a form at the top, ${tops} of them forms there, for the engine as for the server)`);
