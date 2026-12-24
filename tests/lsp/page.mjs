// What an editor without a grammar and without a process asks of the
// language server: the strings, numbers, comments and markup among the
// tokens by meaning (the option `lexical`), and -- of the server a page
// keeps (a program whose name ends in .wasm) -- that it names no command
// that would start the engine and refuses one that is asked all the same.
// And the two requests of the server's own: the files that are the
// specification of a file (dsssl/files), the rules for an element known by
// its name alone (dsssl/rules).
//
//   node page.mjs <dssslls | dssslls.wasm> <data directory> <scratch directory>

import { Client, uri } from './client.mjs';
import { readFileSync, cpSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';

const [program, data, scratch] = process.argv.slice(2);
mkdirSync(scratch, { recursive: true });
cpSync(data, scratch, { recursive: true });
const main = join(scratch, 'main.dsl');
const text = readFileSync(main, 'utf8');
const kept = program.endsWith('.wasm');

let checks = 0;
const failed = [];
function check(name, ok, detail) {
  checks++;
  if (!ok) failed.push(name + (detail !== undefined ? ': ' + (typeof detail === 'string' ? detail : JSON.stringify(detail)) : ''));
}

// the tokens of an answer, each with its text: [line, character, length, type, modifiers, text]
function tokens(data, text, legend) {
  const lines = text.split('\n');
  const out = [];
  let line = 0, character = 0;
  for (let i = 0; i < data.length; i += 5) {
    if (data[i] > 0) { line += data[i]; character = data[i + 1]; } else character += data[i + 1];
    out.push({ line, character, length: data[i + 2], type: legend[data[i + 3]], text: lines[line].slice(character, character + data[i + 2]) });
  }
  return out;
}

// ---- without the option: the tokens an editor with a grammar gets ----------
let c = new Client(program);
let started = await c.start(scratch);
let legend = started.capabilities.semanticTokensProvider.legend.tokenTypes;
check('without the option the legend is the nine names by meaning', legend.join(' ') === 'keyword function variable parameter class property namespace type macro', legend);
c.open(main, text);
const plain = (await c.request('textDocument/semanticTokens/full', { textDocument: { uri: uri(main) } })).data;
check('the commands that start the engine are named by a server that is a program, and by none that a page keeps',
  kept ? started.capabilities.executeCommandProvider === undefined
       : started.capabilities.executeCommandProvider.commands.join(' ') === 'dsssl.check dsssl.buildPdf dsssl.buildFot',
  started.capabilities.executeCommandProvider);
if (kept) {
  let refused = '';
  try { await c.request('workspace/executeCommand', { command: 'dsssl.check', arguments: [uri(main)] }); } catch (e) { refused = e.message; }
  check('a command asked of it all the same is refused, with the reason', /starts no engine/.test(refused), refused);
  check('... and nothing was said of the file for it', (await c.problemsOf(main)).length === 0);
}
await c.stop();

// ---- with it ---------------------------------------------------------------------
c = new Client(program);
started = await c.start(scratch, { lexical: true });
legend = started.capabilities.semanticTokensProvider.legend.tokenTypes;
check('with it the legend names strings, numbers and comments behind them',
  legend.join(' ') === 'keyword function variable parameter class property namespace type macro string number comment', legend);
// a text with everything in it: a comment, a string over two lines, a number
// with a unit, a character, a boolean, markup, an entity
const more = text.replace('<style-specification-body>', `<style-specification-body>
; a comment, with (parentheses) and "a string" in it
(define %page-lexical% (list 12pt #\\a #t "one
two" 3))  ; and one behind code
<!-- a comment of the document -->
`);
check('the text to colour was made', more !== text);
c.open(main, more);
const got = tokens((await c.request('textDocument/semanticTokens/full', { textDocument: { uri: uri(main) } })).data, more, legend);
const of = type => got.filter(t => t.type === type).map(t => t.text);
check('a comment is one token to the end of its line, whatever stands in it',
  of('comment').includes('; a comment, with (parentheses) and "a string" in it') && of('comment').includes('; and one behind code'), of('comment'));
check('a comment of the document is a comment', of('comment').includes('<!-- a comment of the document -->'), of('comment'));
check('a string over two lines is said line by line', of('string').includes('"one') && of('string').includes('two"'), of('string'));
check('a number with its unit, a character and a boolean are numbers',
  ['12pt', '#\\a', '#t', '3'].every(n => of('number').includes(n)), of('number'));
check('markup and entities are told apart from the expressions', of('macro').some(m => m.startsWith('<style-specification')) && of('macro').some(m => m.startsWith('<!DOCTYPE')), of('macro').slice(0, 6));
check('what a name means is still said: a definition, a form', got.some(t => t.type === 'keyword' && t.text === 'define') && got.some(t => t.type === 'variable' && t.text === '%page-lexical%'), got.slice(0, 12));
const order = got.every((t, i) => i === 0 || t.line > got[i - 1].line || (t.line === got[i - 1].line && t.character >= got[i - 1].character + got[i - 1].length));
check('the tokens stand one behind the other and none over another', order);
check('no token is empty and each lies in its line', got.every(t => t.length > 0 && t.text.length === t.length));
check('without the option there are fewer', plain.length > 0 && plain.length / 5 < got.length, [plain.length / 5, got.length]);

// ---- the two requests of the server's own ---------------------------------------------
const rules = join(scratch, 'rules.dsl'), lib = join(scratch, 'lib.dsl');
const members = await c.request('dsssl/files', { textDocument: { uri: uri(main) } });
check('the files that are the specification of a file, the main one first, each once',
  members[0] === uri(main) && members.includes(uri(rules)) && members.includes(uri(lib)) && new Set(members).size === members.length, members);
const again = await c.request('dsssl/files', { textDocument: { uri: uri(rules) } });
check('... the same asked from a file it takes in', JSON.stringify(again) === JSON.stringify(members), again);
let for_element = await c.request('dsssl/rules', { textDocument: { uri: uri(main) }, name: 'em' });
check('the rules for an element known by its name alone', for_element.length === 1 && for_element[0].uri === uri(rules) && for_element[0].range.start.line === 14, for_element);
for_element = await c.request('dsssl/rules', { textDocument: { uri: uri(main) }, name: 'p' });
check('... one with a pattern of several names is the rule of its last', for_element.length === 1 && for_element[0].range.start.line === 8, for_element);
for_element = await c.request('dsssl/rules', { textDocument: { uri: uri(main) }, name: 'nothing-of-the-kind' });
check('... none for a name no rule has', for_element.length === 0, for_element);
await c.stop();

if (failed.length) {
  console.log(`dssslls-page${kept ? ' (wasm)' : ''}: FAIL (${failed.length} of ${checks})`);
  for (const f of failed) console.log('  ' + f);
  process.exit(1);
}
console.log(`dssslls-page${kept ? ' (wasm)' : ''}: PASS (${checks} checks: the strings, numbers, comments and markup among the tokens by meaning for an editor that asks for them; the files of a specification and the rules for an element by its name${kept ? '; no command that starts the engine named by a server a page keeps, and one asked refused' : ''})`);
