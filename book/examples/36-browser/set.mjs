// The engine as a library: one instance, one run after another.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const web = process.env.DAZZLE_WEB;
const { MemoryFiles } = await import(pathToFileURL(join(web, 'wasi.mjs')));
const { Engine } = await import(pathToFileURL(join(web, 'engine.mjs')));
const module = await WebAssembly.compile(readFileSync(join(web, 'engine.wasm')));

// The files of the page. The engine lays its prolog and its catalog under
// the home directory the first time, so there has to be one.
const files = new MemoryFiles({
  '/work/xml.dcl': readFileSync('xml.dcl'),
  '/work/note.xml': readFileSync('note.xml'),
  '/work/note.dsl': readFileSync('note.dsl'),
});
files.dirs.add('/home');

const engine = new Engine(module, {
  env: { HOME: '/home', DAZZLE_FONTS: '/fonts' },
  cwd: '/work',
  files,
});

// The words of a page, in the order they are drawn.
const words = page => page.ops.filter(op => op[0] === 'text').map(op => op[6]).join(' ');

// 1. A run: the arguments of the program, without its name.
const args = ['-t', 'canvas', '-o', 'pages.json', '-d', 'note.dsl', 'xml.dcl', 'note.xml'];
let run = await engine.run(args);
let description = JSON.parse(files.text('/work/pages.json'));
console.log('status', run.status, '-', description.pages.length, 'page');
console.log(words(description.pages[0]));

// 2. The document changes, and the same instance sets it again.
files.write('/work/note.xml', files.text('/work/note.xml').replace('Nothing of it', 'No byte of it'));
run = await engine.run(args);
description = JSON.parse(files.text('/work/pages.json'));
console.log('status', run.status, '-', words(description.pages[0]).split('. ').pop());

// 3. A mistake in the stylesheet: the messages are the run's.
const sheet = files.text('/work/note.dsl');
files.write('/work/note.dsl', sheet.replace("'italic", "'slanted"));
run = await engine.run(args);
console.log('status', run.status);
console.log(run.stderr.trim());

// 4. Another backend, the same instance: a PDF in the memory of the page.
files.write('/work/note.dsl', sheet);
run = await engine.run(['-t', 'pdf', '-o', 'note.pdf', '-d', 'note.dsl', 'xml.dcl', 'note.xml']);
const pdf = files.read('/work/note.pdf');
console.log('status', run.status, '-', new TextDecoder().decode(pdf.subarray(0, 5)));
console.log('instances:', engine.instances);
