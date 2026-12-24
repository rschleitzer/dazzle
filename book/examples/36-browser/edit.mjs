// A session: a document that is edited, set again after every change.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const web = process.env.DAZZLE_WEB;
const { MemoryFiles } = await import(pathToFileURL(join(web, 'wasi.mjs')));
const { Session } = await import(pathToFileURL(join(web, 'engine.mjs')));
const module = await WebAssembly.compile(readFileSync(join(web, 'engine.wasm')));

const files = new MemoryFiles({
  '/work/xml.dcl': readFileSync('xml.dcl'),
  '/work/log.xml': readFileSync('log.xml'),
  '/work/log.dsl': readFileSync('log.dsl'),
});
files.dirs.add('/home');

const session = new Session(module, {
  env: { HOME: '/home', DAZZLE_FONTS: '/fonts' },
  cwd: '/work',
  files,
});
const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'pages.json',
              '-d', 'log.dsl', 'xml.dcl', 'log.xml'];

// which pages an answer says, by their numbers (the first is 0)
const said = answer => '[' + answer.changed.map(([number]) => number).join(' ') + ']';
// does the page of a number show a word, as the session holds it?
const shows = (number, word) => new TextDecoder().decode(session.pages[number]).includes(`"${word}"`);
// the document, with one text put in the place of another
const write = (was, now) => files.write('/work/log.xml', files.text('/work/log.xml').replace(was, now));

// 0. Nothing is kept yet: a key cannot be set from it.
let answer = await session.type(4, 0, 1, 'x');
console.log('a key before the first setting:', answer.status);

// 1. The first setting says every page; the second, of the same document, none.
answer = await session.set(args);
console.log('set:', answer.status, '-', answer.count, 'pages, said', said(answer));
answer = await session.set(args);
console.log('set again: said', said(answer), '- stylesheet read', session.prepared, 'time');

// 2. A key. The elements are counted from 0 as they begin: log, title,
//    entry, day, p ... The paragraph of the first entry is element 4.
let was = 'The tide gauge was read at six and at noon.';
let now = 'The tide gauge was read at six and at noon, by lamp.';
write(was, now);
answer = await session.type(4, 0, was.length, now);
console.log('a key in a paragraph:', answer.status, '- said', said(answer));

// 3. A key in the title, element 1. The stylesheet shows the title at the
//    foot of every page as well, as a string it makes itself.
was = 'Harbour log';
now = 'Harbour log, week 12';
write(was, now);
answer = await session.type(1, 0, was.length, now);
console.log('a key in the title:', answer.status, '- said', said(answer));
console.log('the foot of the second page says the week:', shows(1, 'week'));

// 4. More than text: the paragraph of the second entry, element 7 in the
//    entry that is element 5, becomes two paragraphs.
write('Fog until ten, then', 'Fog until ten.</p>\n    <p>Then');
answer = await session.change(args, { parent: 5, at: 7, was: 1, now: 2 });
console.log('a paragraph split:', answer.status, '- said', said(answer),
            '- shift', JSON.stringify(answer.shift));
console.log('the changes left something behind:', session.left_behind() > 0);

// 5. The whole document again: what the pages are.
answer = await session.set(args);
console.log('set:', answer.status, '-', answer.count, 'pages, said', said(answer));
console.log('the foot of the second page says the week:', shows(1, 'week'));
console.log('left behind:', session.left_behind(), '- stylesheet read', session.prepared, 'time');
