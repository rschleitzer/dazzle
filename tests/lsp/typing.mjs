// The language server under a hand that types: characters put in and taken
// out at places drawn by chance -- parentheses, quotes, markup among them --,
// and after each every question an editor asks, at a place drawn by chance.
// The text is mostly not a stylesheet while this goes on. The server must
// answer everything and still be there; put back, the text has the problems
// it had.
//
//   node typing.mjs <dssslls> <rounds> <file>...
//
// TYPING_SEED=<number> draws other places.

import { Client, uri } from './client.mjs';
import { readFileSync } from 'node:fs';
import { dirname } from 'node:path';

const [program, rounds, ...files] = process.argv.slice(2);
let seed = Number(process.env.TYPING_SEED || 20261224);
const chance = n => { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed % n; };
const PIECES = ['(', ')', '"', "'", ' ', '\n', ';', '#', '&', '<', '>', '<!--', '-->', '<![CDATA[', ']]>', '&x;', '#\\', ':', 'a', '(define ', '(make ', '(element ', '(let ((', '#!key', '1pt', '`', ',', '\\', '\u00e9', '\ud83d\ude00', '</style-specification>', '<!ENTITY x SYSTEM "y">', 'use="', '\t'];
const failed = [];
let asked = 0, strokes = 0;

for (const file of files) {
  const c = new Client(program);
  let gone = false;
  c.exited.then(() => { gone = true; });
  await c.start(dirname(file));
  const original = readFileSync(file, 'utf8');
  let text = original;
  c.open(file, text);
  const before = JSON.stringify(await c.problemsOf(file));
  let version = 1;
  const positionOf = offset => {
    const head = text.slice(0, offset);
    const line = head.split('\n').length - 1;
    return { line, character: offset - (head.lastIndexOf('\n') + 1) };
  };
  const undo = [];
  for (let round = 0; round < Number(rounds) && !gone; round++) {
    // a stroke: a piece put in, or some characters taken out
    const at = chance(text.length + 1);
    if (chance(3) > 0) {
      const piece = PIECES[chance(PIECES.length)];
      const p = positionOf(at);
      c.change(file, ++version, [p.line, p.character, p.line, p.character, piece]);
      text = text.slice(0, at) + piece + text.slice(at);
    } else {
      let to = Math.min(text.length, at + 1 + chance(12));
      // never half of a character of two code units
      const whole = i => !(i > 0 && i < text.length && text.charCodeAt(i - 1) >= 0xd800 && text.charCodeAt(i - 1) < 0xdc00);
      let from = at;
      while (!whole(from)) from--;
      while (!whole(to)) to++;
      const a = positionOf(from), b = positionOf(to);
      c.change(file, ++version, [a.line, a.character, b.line, b.character, '']);
      text = text.slice(0, from) + text.slice(to);
    }
    strokes++;
    const position = positionOf(chance(text.length + 1));
    const doc = { textDocument: { uri: uri(file) } };
    const here = { ...doc, position };
    const questions = [
      ['textDocument/completion', here], ['textDocument/hover', here], ['textDocument/signatureHelp', here],
      ['textDocument/definition', here], ['textDocument/implementation', here], ['textDocument/references', { ...here, context: { includeDeclaration: true } }],
      ['textDocument/documentHighlight', here], ['textDocument/prepareRename', here], ['textDocument/rename', { ...here, newName: 'renamed' }],
      ['textDocument/prepareCallHierarchy', here], ['textDocument/documentSymbol', doc], ['textDocument/foldingRange', doc],
      ['textDocument/selectionRange', { ...doc, positions: [position] }], ['textDocument/semanticTokens/full', doc],
      ['textDocument/formatting', { ...doc, options: { tabSize: 2, insertSpaces: true } }],
      ['textDocument/onTypeFormatting', { ...here, ch: '\n', options: { tabSize: 2, insertSpaces: true } }],
      ['textDocument/codeAction', { ...doc, range: { start: position, end: position }, context: { diagnostics: (c.problems.get(uri(file)) || []).slice(0, 4) } }],
      ['workspace/symbol', { query: 'a' }],
    ];
    // some of them each round, all of them over the rounds
    for (let q = 0; q < 6 && !gone; q++) {
      const [method, params] = questions[chance(questions.length)];
      asked++;
      const answer = await Promise.race([c.request(method, params).then(() => 'answered', e => e.code === -32803 ? 'answered' : 'error ' + e.message), c.exited.then(() => 'gone')]);
      if (answer !== 'answered') { failed.push(`${file}: ${method} after ${strokes} strokes: ${answer}`); break; }
    }
    if (failed.length) break;
  }
  if (gone) { failed.push(`${file}: the server ended after ${strokes} strokes`); continue; }
  if (failed.length) { await c.stop(); continue; }
  c.change(file, ++version, original);
  const after = JSON.stringify(await c.problemsOf(file));
  if (after !== before) failed.push(`${file}: put back, the text has other problems than before`);
  const code = await c.stop();
  if (code !== 0) failed.push(`${file}: the server ended with ${code}`);
}

if (failed.length) {
  console.log(`dssslls-typing: FAIL (${failed.length})`);
  for (const f of failed) console.log('  ' + f.slice(0, 400));
  process.exit(1);
}
console.log(`dssslls-typing: PASS (${strokes} strokes at places drawn by chance in ${files.length} files, ${asked} questions between them: each answered, the server still there, and the text put back has the problems it had)`);
