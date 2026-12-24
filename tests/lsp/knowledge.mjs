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
import { writeFileSync, mkdirSync, copyFileSync, readFileSync, readdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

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

// ---- what the engine has beyond the standard ---------------------------------
// The server takes the public identifiers from the engine's lists and asks
// an interpreter what it binds to each. Held here from both sides: the
// engine's source is read for every identifier and name it compares -- one
// that is bound and not said is a failure --, and the engine's program is
// asked, backend by backend, whether it takes what the server says.
const extensions = table.extensions;
const xClasses = extensions['flow-object-classes'], xCharacteristics = extensions.characteristics, xProcedures = extensions.procedures;
const BACKENDS = ['sgml', 'xml', 'rtf', 'tex', 'html', 'mif', 'pdf', 'fot'];
const HEAD = '<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">\n';
const said = (file, options, document = 'empty.xml') => spawnSync(engine, [...options, '-o', '/dev/null', '-d', file, 'xml.dcl', document],
  { cwd: dir, maxBuffer: 1 << 26, env: { ...process.env, SP_ENCODING: 'utf-8' } }).stderr.toString();
{
  const packages = join(dirname(fileURLToPath(import.meta.url)), '..', '..', 'packages', 'dazzle');
  const version = readdirSync(packages).filter(n => /^\d/.test(n)).sort().at(-1);
  const read = name => readFileSync(join(packages, version, 'dazzle', name), 'utf8');
  const body = (source, name) => {
    const from = source.indexOf(`    procedure ${name}(`) >= 0 ? source.indexOf(`    procedure ${name}(`) : source.indexOf(`    function ${name}(`);
    const to = source.slice(from + 20).search(/\n    (procedure|function) /);
    return from < 0 ? '' : source.slice(from, from + 20 + to);
  };
  const compared = text => [...text.matchAll(/equals\(StringC\("([^"]+)"\)\)/g)].map(m => m[1]);
  const interpreter = read('Interpreter.scaly');
  let bound = 0;
  for (const procedure of ['match_rtf_extension', 'match_pdf_extension', 'match_tex_extension', 'install_extension_inherited_c', 'install_extension_flow_object_class']) {
    const names = compared(body(interpreter, procedure));
    if (!names.length) failed.push(`the engine's ${procedure} compares nothing any more: where are the extensions bound now?`);
    for (const name of names) {
      bound++;
      const listed = name.startsWith('UNREGISTERED::')
        ? [...xClasses, ...xCharacteristics].some(e => e.id === name)
        : xCharacteristics.some(e => e.id.endsWith('//Characteristic::' + name));
      if (!listed) failed.push(`the engine binds "${name}" (${procedure}), and the server does not say it: it is missing in the engine's Extensions`);
    }
  }
  for (const name of compared(body(read('Style.scaly'), 'is_transform_nic_name')))
    if (!xClasses.some(c => c.characteristics.includes(name))) failed.push(`the engine takes the keyword "${name}:" for a class of the transformation, and the server says it of none`);
  for (const e of [...xClasses, ...xCharacteristics]) if (!e.backends.length) failed.push(`${e.id}: said, and bound under no backend`);
  for (const id of xProcedures.map(e => e.id)) if (!table['external-procedures'].includes(id)) failed.push(`${id}: no external procedure of the engine`);
  if (xClasses.length < 11 || xCharacteristics.length < 38 || xProcedures.length < 8 || bound < 60)
    failed.push(`only ${xClasses.length} classes, ${xCharacteristics.length} characteristics, ${xProcedures.length} procedures of extensions (${bound} names compared in the engine)`);
}

// each characteristic under each backend: bound, it refuses a value of
// another kind where a rule is carried out; not bound, it takes anything
let boundPairs = 0;
{
  const WRONG = { 0: "'no-truth-value", 1: '"no length"', 4: '12pt', 5: '"no number"' };
  let sheet = HEAD;
  xCharacteristics.forEach((c, i) => { sheet += `(declare-characteristic x${i} "${c.id}" #f)\n`; });
  sheet += '(root (make sequence\n';
  const first = sheet.split('\n').length;
  xCharacteristics.forEach((c, i) => { sheet += `  (make sequence x${i}: ${WRONG[c.kind] ?? '(list)'} (empty-sosofo))\n`; });
  sheet += '))\n';
  writeFileSync(join(dir, 'characteristics.dsl'), sheet);
  for (const backend of BACKENDS) {
    const refused = new Set();
    for (const line of said('characteristics.dsl', ['-t', backend]).split('\n')) {
      const m = /:characteristics\.dsl:(\d+):\d+:E: invalid value for "x(\d+)" characteristic/.exec(line);
      if (m) refused.add(Number(m[2]));
    }
    xCharacteristics.forEach((c, i) => {
      const says = c.backends.includes(backend);
      if (says) boundPairs++;
      if (says !== refused.has(i)) failed.push(`${c.id} under -t ${backend}: for the server ${says ? 'bound' : 'not bound'}, and the engine ${refused.has(i) ? 'refuses a value of another kind' : 'takes any value'}`);
    });
  }
}

// each class of an extension under each backend, with every keyword some
// class of one takes and a few that none does
let classPairs = 0;
{
  const keys = [...new Set([...xClasses.flatMap(c => c.characteristics), 'quadding-of-no-class', 'left-header', 'orientation'])];
  for (const backend of BACKENDS) {
    let sheet = HEAD;
    xClasses.forEach((c, i) => { sheet += `(declare-flow-object-class x${i} "${c.id}")\n`; });
    const lines = [];
    xClasses.forEach((c, i) => { for (const key of keys) { lines.push([c, key]); sheet += `(element e${lines.length} (make x${i} ${key}: #f))\n`; } });
    const content = sheet.split('\n').length;
    xClasses.forEach((c, i) => { sheet += `(element c${i} (make x${i} (empty-sosofo)))\n`; });
    writeFileSync(join(dir, 'classes.dsl'), sheet);
    const refused = new Set(), atomic = new Set();
    for (const line of said('classes.dsl', ['-t', backend]).split('\n')) {
      let m = /:classes\.dsl:(\d+):\d+:E: .*is not a valid keyword in a make expression/.exec(line);
      if (m) refused.add(Number(m[1]) - 1 - xClasses.length - 1);
      m = /:classes\.dsl:(\d+):\d+:E: content expression cannot be specified/.exec(line);
      if (m) atomic.add(Number(m[1]) - content);
    }
    lines.forEach(([c, key], n) => {
      // under a backend that does not bind it a class is a sequence for the
      // transformation, and elsewhere one the engine does not know, which
      // takes every keyword
      const says = c.backends.includes(backend) ? c.characteristics.includes(key) : backend !== 'sgml' && backend !== 'xml';
      classPairs++;
      if (says !== !refused.has(n)) failed.push(`make of ${c.id} with ${key}: under -t ${backend}: for the server ${says ? 'taken' : 'refused'}, the engine ${refused.has(n) ? 'refuses it' : 'takes it'}`);
    });
    xClasses.forEach((c, i) => {
      const says = c.backends.includes(backend) && !!c.atomic;
      if (says !== atomic.has(i)) failed.push(`make of ${c.id} with content under -t ${backend}: for the server ${says ? 'refused' : 'taken'}, the engine ${atomic.has(i) ? 'refuses it' : 'takes it'}`);
    });
  }
}

// the procedures an external-procedure reaches: the engine counts the
// arguments of a call when it loads the stylesheet
{
  let sheet = HEAD;
  xProcedures.forEach((p, i) => { sheet += `(define x${i} (external-procedure "${p.id}"))\n`; });
  const few = sheet.split('\n').length;
  xProcedures.forEach((p, i) => { sheet += `(element f${i} (x${i}${' 1'.repeat(Math.max(0, p.required - 1))}))\n`; });
  const many = sheet.split('\n').length;
  xProcedures.forEach((p, i) => { sheet += `(element m${i} (x${i}${' 1'.repeat(p.required + p.optional + 1)}))\n`; });
  const right = sheet.split('\n').length;
  xProcedures.forEach((p, i) => { sheet += `(element r${i} (x${i}${' 1'.repeat(p.required)}))\n`; });
  writeFileSync(join(dir, 'procedures.dsl'), sheet);
  const missing = new Set(), over = new Set(), other = new Set();
  for (const line of said('procedures.dsl', ['-t', 'fot']).split('\n')) {
    const m = /:procedures\.dsl:(\d+):\d+:E: (.*)/.exec(line);
    if (!m) continue;
    const at = Number(m[1]);
    if (/missing argument/.test(m[2]) && at >= few && at < many) missing.add(at - few);
    else if (/too many arguments/.test(m[2]) && at >= many && at < right) over.add(at - many);
    else if (at >= right && /argument/.test(m[2])) other.add(at - right);
  }
  xProcedures.forEach((p, i) => {
    if ((p.required > 0) !== missing.has(i)) failed.push(`${p.id} with ${p.required - 1} arguments: the server says ${p.required} are needed, and the engine ${missing.has(i) ? 'misses one' : 'misses none'}`);
    if (!p.rest !== over.has(i)) failed.push(`${p.id} with ${p.required + p.optional + 1} arguments: for the server ${p.rest ? 'any number' : 'too many'}, and the engine ${over.has(i) ? 'says too many' : 'says nothing'}`);
    if (other.has(i)) failed.push(`${p.id} with ${p.required} arguments: the engine counts otherwise`);
  });
}

// the units, and what only the option -2 has: units and procedures
let optional = 0;
{
  const units = [...table.units, ...extensions['units-option2'], 'pi', 'px'];
  let sheet = HEAD;
  units.forEach((u, i) => { sheet += `(element u${i} (make paragraph font-size: 1${u}))\n`; });
  const second = names.filter(n => n.option2 && n.procedure);
  const from = sheet.split('\n').length;
  second.forEach((n, i) => { sheet += `(element p${i} (list ${n.name}))\n`; });
  writeFileSync(join(dir, 'option.dsl'), sheet);
  const unknown = options => {
    const lines = new Set();
    for (const line of said('option.dsl', [...options, '-t', 'fot']).split('\n')) {
      const m = /:option\.dsl:(\d+):\d+:E: (quantity "[^"]*" undefined|reference to undefined variable)/.exec(line);
      if (m) lines.add(Number(m[1]));
    }
    return lines;
  };
  const plain = unknown([]), with2 = unknown(['-2']);
  units.forEach((u, i) => {
    const engineSays = !plain.has(i + 2) ? 'a unit' : !with2.has(i + 2) ? 'a unit with -2' : 'no unit';
    const serverSays = table.units.includes(u) ? 'a unit' : extensions['units-option2'].includes(u) ? 'a unit with -2' : 'no unit';
    if (engineSays !== serverSays) failed.push(`1${u}: for the server ${serverSays}, for the engine ${engineSays}`);
  });
  second.forEach((n, i) => {
    optional++;
    if (!plain.has(from + i) || with2.has(from + i)) failed.push(`${n.name}: the server says a procedure with -2 only, and the engine ${plain.has(from + i) ? 'does not know it with -2 either' : 'knows it without'}`);
  });
  if (!second.length || !extensions['units-option2'].length) failed.push('nothing is said to need the option -2');
  // and a keyword that ends in a question mark, written without it
  writeFileSync(join(dir, 'mark.dsl'), HEAD + '(element e (make paragraph keep-with-next: #t))\n');
  const refuses = options => /is not a valid keyword/.test(said('mark.dsl', [...options, '-t', 'fot']));
  if (!refuses([]) || refuses(['-2'])) failed.push(`keep-with-next: without its question mark: the server says the option -2 takes it and nothing else does; the engine ${refuses([]) ? 'refuses it' : 'takes it'}, and with -2 ${refuses(['-2']) ? 'refuses it' : 'takes it'}`);
}

// the comparisons the prolog makes out of other procedures
for (const name of ['char-ci=?', 'char-ci<?', 'char-ci>?', 'char-ci<=?', 'char-ci>=?', 'string-ci=?', 'string-ci<?', 'string-ci>?', 'string-ci<=?', 'string-ci>=?']) {
  const p = names.find(n => n.name === name)?.procedure;
  if (!p || p.required !== 2 || p.optional !== 0 || p.rest || !p.prolog) failed.push(`${name}: ${JSON.stringify(p)}`);
}

// a scroll under -t pdf: the engine sets what it holds on pages, and the
// server has no warning of it (it had one while the engine stopped there)
{
  writeFileSync(join(dir, 'scroll.dsl'), HEAD + '(root (make scroll (make paragraph (literal "a scroll"))))\n');
  const run = spawnSync(engine, ['-t', 'pdf', '-o', join(dir, 'scroll.pdf'), '-d', 'scroll.dsl', 'xml.dcl', 'empty.xml'], { cwd: dir, env: { ...process.env, SP_ENCODING: 'utf-8' } });
  if (run.status !== 0 || /index out of bounds/.test(run.stderr.toString() + run.stdout.toString()))
    failed.push(`the engine does not set a scroll under -t pdf (status ${run.status}): ${(run.stderr.toString() + run.stdout.toString()).slice(0, 200)}`);
}

// A characteristic of the engine's ignored kind: any value is taken and kept,
// and no backend is handed it -- but a backend may read it where it is kept
// (asis-wrap-char: under -t pdf). Which backend does is the one thing the
// server says of a characteristic that the engine's table does not say, so
// it is asked of the engine here: one stylesheet under each backend, with
// each such characteristic set and not set, and whether what is written is
// the same. A characteristic the server calls ignored must change nothing
// anywhere; one it says a backend sets must change what that backend
// writes, and nothing else. (-t sgml and -t xml set no paragraph.)
const KEPT = 9;   // the engine's IC_IGNORED
const TRIED = {   // a value that is not the initial one, and would show
  'line-miter-limit': '2', 'alignment-point-offset': '20', 'hyphenation-char': '#\\=', 'asis-truncate-char': '#\\$', 'asis-wrap-char': '#\\+',
  'first-line-align': '#\\.', 'hyphenation-exceptions': '\'("in-com-pre-hen-si-bi-li-ties")', 'box-corner-rounded': '#t', 'table-corner-rounded': '#t',
  'allowed-ligatures': '\'(#\\f)', 'line-number': '(literal "7")', 'line-spacing-priority': '\'force', 'char-map': '(lambda (c) c)',
};
const kept = inherited.filter(n => n.inherited.kind === KEPT);
const FORMATS = ['fot', 'rtf', 'tex', 'html', 'mif', 'pdf'];
let keptAsked = 0, keptSet = 0;
{
  const long = 'incomprehensibilities of an extraordinarily officious affiliation, 1.5 and 22.75, '.repeat(6);
  // text that is justified and may be parted, lines kept as they are and
  // too long (broken, cut off), boxes, rules, a table, a field
  const content = `
  (make paragraph hyphenate?: #t quadding: 'justify (literal "${long}"))
  (make paragraph lines: 'asis-wrap font-family-name: "Courier" (literal "${long}"))
  (make paragraph lines: 'asis-truncate font-family-name: "Courier" (literal "${long}"))
  (make box display?: #t (make paragraph (literal "in a box")))
  (make paragraph (literal "a ") (make box (literal "b")) (make rule orientation: 'escapement length: 20pt) (literal " c"))
  (make rule orientation: 'horizontal length: 40pt line-thickness: 3pt)
  (make table (make table-column width: 30mm)
    (make table-row (make table-cell (make paragraph (literal "1.5"))))
    (make table-row (make table-cell (make paragraph (literal "22.75")))))
  (make paragraph (make line-field field-width: 20pt (literal "1.")) (literal "an item"))`;
  const written = (name, more, backend) => {
    // the HTML backend writes a scroll, the others pages
    const around = backend === 'html' ? `(make scroll font-size: 10pt line-spacing: 12pt ${more}`
      : `(make simple-page-sequence page-width: 120mm page-height: 160mm left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
  font-size: 10pt line-spacing: 12pt ${more}`;
    writeFileSync(join(dir, name + '.dsl'), HEAD + `(root ${around}${content}))\n`);
    // one name for both: a backend may write the name of its file into it
    const file = join(dir, `kept.${backend}`);
    writeFileSync(file, '');
    const run = spawnSync(engine, ['-t', backend, '-o', file, '-d', name + '.dsl', 'xml.dcl', 'empty.xml'], { cwd: dir, env: { ...process.env, SP_ENCODING: 'utf-8' } });
    return { status: run.status, said: run.stderr.toString().replaceAll(name + '.dsl', 'x.dsl'), bytes: readFileSync(file) };
  };
  const changes = new Map(kept.map(n => [n.name, []]));
  for (const backend of FORMATS) {
    const plain = written('kept-plain', '', backend);
    if (plain.status !== 0 || plain.bytes.length < 500) { failed.push(`-t ${backend} writes nothing of the stylesheet the ignored characteristics are tried on (status ${plain.status}, ${plain.bytes.length} bytes): ${plain.said.slice(0, 200)}`); continue; }
    for (const n of kept) {
      if (!(n.name in TRIED)) continue;
      keptAsked++;
      const set = written('kept-set', `${n.name}: ${TRIED[n.name]}`, backend);
      if (set.status !== plain.status || set.said !== plain.said || !set.bytes.equals(plain.bytes)) changes.get(n.name).push(backend);
    }
  }
  for (const n of kept) {
    if (!(n.name in TRIED)) { failed.push(`${n.name}: a characteristic the engine keeps without handing it to a backend, and this test has no value to try it with (TRIED)`); continue; }
    const serverSays = n.inherited.ignored ? [] : n.inherited['set-under'] ?? ['?'];
    const engineSays = changes.get(n.name);
    if (engineSays.length) keptSet++;
    if (serverSays.join(' ') !== engineSays.join(' '))
      failed.push(`${n.name}: the server says ${serverSays.length ? 'it is set under ' + serverSays.join(', ') : 'the engine makes nothing of it'}, and with ${n.name}: ${TRIED[n.name]} the engine writes ${engineSays.length ? 'something else under ' + engineSays.join(', ') : 'the same under every backend'} (Knowledge.set_under)`);
  }
  for (const n of inherited) if (n.inherited.kind !== KEPT && (n.inherited.ignored || n.inherited['set-under'])) failed.push(`${n.name}: called ignored, and not of the kind the engine keeps and hands to no backend`);
  if (kept.length < 10) failed.push(`only ${kept.length} characteristics of the kind the engine keeps and hands to no backend`);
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

// ... and the server says so where such a characteristic is written: a note
// at each the engine makes nothing of, none at one a backend sets, and in
// what it shows for the pointer the backend
{
  const path = join(dir, 'kept.dsl');
  const text = HEAD + '(element e (make paragraph\n' + kept.map(n => `  ${n.name}: ${TRIED[n.name] ?? '#f'}\n`).join('') + '  (process-children)))\n';
  writeFileSync(path, text);
  client.open(path, text);
  const found = await client.problemsOf(path);
  for (const [i, n] of kept.entries()) {
    const noted = found.some(d => d.code === 'ignored' && d.range.start.line === i + 2);
    if (noted !== !!n.inherited.ignored) failed.push(`${n.name}: in a make: ${noted ? 'a note' : 'no note'} that the engine makes nothing of it, and the server's table says ${n.inherited.ignored ? 'it makes nothing of it' : 'a backend sets it'}`);
    const shown = JSON.stringify((await client.request('textDocument/hover', client.at(path, i + 2, 3)))?.contents ?? '');
    const says = /makes nothing of it/.test(shown), under = (n.inherited['set-under'] ?? []).every(b => shown.includes('-t ' + b));
    if (!says || (n.inherited.ignored ? /set under/.test(shown) : !/set under/.test(shown) || !under)) failed.push(`${n.name}: for the pointer: ${shown.slice(0, 300)}`);
  }
  const others = found.filter(d => d.code !== 'ignored');
  if (others.length) failed.push(`the stylesheet of the kept characteristics has other problems: ${JSON.stringify(others.slice(0, 3))}`);
}

// every extension has a sentence that says what it is for
{
  const ids = [...extensions['flow-object-classes'], ...extensions.characteristics, ...extensions.procedures].map(e => e.id);
  const path = join(dir, 'said.dsl');
  const text = HEAD + ids.map((id, i) => `(declare-${/Flow Object Class::/.test(id) ? 'flow-object-class' : /Characteristic::/.test(id) ? 'characteristic' : 'x'} x${i} "${id}"${/Characteristic::/.test(id) ? ' #f' : ''})\n`).join('');
  writeFileSync(path, text);
  client.open(path, text);
  await client.problemsOf(path);
  for (const [i, id] of ids.entries()) {
    if (/Procedure::/.test(id)) continue;
    const shown = (await client.request('textDocument/hover', client.at(path, i + 1, text.split('\n')[i + 1].indexOf('"') + 3)))?.contents;
    const value = typeof shown === 'string' ? shown : shown?.value ?? '';
    // the kind and the backends, a blank line, and the sentence
    if (!/\n\n\S/.test(value)) failed.push(`${id}: nothing said of what it is for (notes.extension): ${JSON.stringify(value).slice(0, 200)}`);
  }
}
await client.stop();

if (failed.length) {
  console.log(`dssslls-knowledge: FAIL (${failed.length})`);
  for (const f of failed) console.log('  ' + f);
  process.exit(1);
}
console.log(`dssslls-knowledge: PASS (${forms.length} forms, ${procedures.length} procedures, ${classes.length} flow object classes, ${inherited.length} inherited characteristics, ${table.symbols.length} symbols, ${table.characters.length} named characters read from the engine; ${pairs.length} pairs of a class and a keyword asked of the engine, ${taken} taken, as the server says; ${atoms} classes that take no content, as the server says; of the extensions ${xClasses.length} classes, ${xCharacteristics.length} characteristics and ${xProcedures.length} procedures, every name the engine's source binds among them, ${boundPairs} bindings of a characteristic and ${classPairs} pairs of a class and a keyword asked of the engine under each backend; ${optional} procedures and ${extensions['units-option2'].length} unit only the option -2 has; ${heads} first words of a form at the top, ${tops} of them forms there, for the engine as for the server; ${kept.length} characteristics the engine keeps and hands to no backend, each set and not set under ${FORMATS.length} backends: ${keptSet} that a backend reads all the same, as the server says)`);
