// The language server asked as an editor asks it: every feature on a small
// specification of three files -- a main file, a file its body takes in by
// an entity, and an external specification found through a catalog.
//
//   node features.mjs <dssslls> <data directory> <scratch directory> [dazzle]
//
// The data is copied to the scratch directory first: nothing is written into
// the tree. With an engine the commands that run it are tried as well.

import { Client, uri, place, applied } from './client.mjs';
import { readFileSync, writeFileSync, cpSync, existsSync, mkdirSync, rmSync } from 'node:fs';
import { join } from 'node:path';

const [program, data, scratch, engine] = process.argv.slice(2);
mkdirSync(scratch, { recursive: true });
cpSync(data, scratch, { recursive: true });
const main = join(scratch, 'main.dsl'), rules = join(scratch, 'rules.dsl'), lib = join(scratch, 'lib.dsl');
const text = { [main]: readFileSync(main, 'utf8'), [rules]: readFileSync(rules, 'utf8'), [lib]: readFileSync(lib, 'utf8') };

let checks = 0;
const failed = [];
function check(name, ok, detail) {
  checks++;
  if (!ok) failed.push(name + (detail !== undefined ? ': ' + (typeof detail === 'string' ? detail : JSON.stringify(detail)) : ''));
}
const codes = list => list.map(d => d.code).sort().join(' ');
const labels = result => result.items.map(i => i.label);

const c = new Client(program);
const started = await c.start(scratch);
check('the server names itself', started.serverInfo.name === 'dssslls');
check('positions are counted in UTF-16 code units', started.capabilities.positionEncoding === 'utf-16');

// ---- three files, one specification ---------------------------------------
c.open(main, text[main]);
check('the main file has no problem', (await c.problemsOf(main)).length === 0, await c.problemsOf(main));
c.open(rules, text[rules]);
check('a file taken in by an entity has none: its names are found in the main file and the library',
  (await c.problemsOf(rules)).length === 0, await c.problemsOf(rules));
c.open(lib, text[lib]);
check('the library\'s definition the main file defines itself is said to be overridden',
  codes(await c.problemsOf(lib)) === 'overridden', await c.problemsOf(lib));

// a version of a file with one thing replaced, sent as that one change
let version = 1;
async function edited(path, what, by, nth = 0) {
  const [line, character] = place(text[path], what, 0, nth);
  const lines = what.split('\n');
  const end = lines.length > 1 ? [line + lines.length - 1, lines.at(-1).length] : [line, character + what.length];
  c.change(path, ++version, [line, character, ...end, by]);
  const at = text[path].indexOf(what, nth ? text[path].indexOf(what) + 1 : 0);
  text[path] = text[path].slice(0, at) + by + text[path].slice(at + what.length);
  return c.problemsOf(path);
}

// ---- problems, as one types -------------------------------------------------
let found = await edited(rules, '(library-space)', '(librari-space)');
check('a name nothing defines is an error in a rule', found.length === 1 && found[0].code === 'unknown-name' && found[0].severity === 1, found);
check('... at the name', found[0] && found[0].range.start.line === 10 && found[0].range.start.character === 19 && found[0].range.end.character === 32, found[0]);
let actions = await c.request('textDocument/codeAction', { textDocument: { uri: uri(rules) }, range: found[0].range, context: { diagnostics: found } });
check('... and a fix defines it', actions.length === 1 && /Define "librari-space"/.test(actions[0].title)
  && applied(text[rules], actions[0].edit.changes[uri(rules)]).includes('(define (librari-space)\n  #f)\n\n(element (doc p)'), actions);
found = await edited(rules, '(librari-space)', '(library-space)');
check('the name put right, the problem is gone', found.length === 0, found);

found = await edited(rules, '(heading-size 1)', '(heading-size)');
check('too few arguments for a procedure of another file', codes(found) === 'arguments' && /takes 1 argument, here are 0/.test(found[0].message), found);
found = await edited(rules, '(heading-size)', '(heading-size 1 2)');
check('too many', codes(found) === 'arguments' && /takes 1 argument, here are 2/.test(found[0].message), found);
found = await edited(rules, '(heading-size 1 2)', '(heading-size 1)');

found = await edited(rules, 'font-weight:', 'font-wait:');
check('a keyword that is no characteristic of the class', codes(found) === 'no-characteristic' && /"font-wait:" is no characteristic of the flow object class "paragraph"/.test(found[0].message), found);
found = await edited(rules, 'font-wait:', 'left-header:');
check('a characteristic of another class', codes(found) === 'no-characteristic', found);
found = await edited(rules, 'left-header:', 'font-weight:');
found = await edited(rules, "'bold", "'bolt");
check('a symbol the engine does not know as a value', codes(found) === 'no-value', found);
found = await edited(rules, "'bolt", "'bold");
found = await edited(rules, '(make paragraph', '(make paragraf');
check('a class the engine does not have', codes(found) === 'unknown-class', found);
found = await edited(rules, '(make paragraf', '(make paragraph');
found = await edited(rules, '(with-mode plain', '(with-mode plane');
check('a mode nothing defines', codes(found) === 'unknown-mode', found);
found = await edited(rules, '(with-mode plane', '(with-mode plain');
check('all of it put right', found.length === 0, found);

found = await edited(rules, "'italic\n      (process-children))))", "'italic\n      (process-children)))");
check('a parenthesis never closed is said at the one that opens', codes(found) === 'unclosed' && found[0].range.start.line === 13 && found[0].range.start.character === 0, found);
found = await edited(rules, "'italic\n      (process-children)))", "'italic\n      (process-children)))))");
check('one too many is said at itself, and a fix takes it away', codes(found) === 'stray-close', found);
actions = await c.request('textDocument/codeAction', { textDocument: { uri: uri(rules) }, range: found[0].range, context: { diagnostics: found } });
check('... the fix', actions.length === 1 && applied(text[rules], actions[0].edit.changes[uri(rules)]) === readFileSync(join(data, 'rules.dsl'), 'utf8'), actions);
found = await edited(rules, "'italic\n      (process-children)))))", "'italic\n      (process-children))))");
found = await edited(rules, '"em")', '"em)');
check('a string never closed', found.some(d => d.code === 'string-open'), found);
found = await edited(rules, '"em)', '"em")');
check('the file is what it was', text[rules] === readFileSync(join(data, 'rules.dsl'), 'utf8') && found.length === 0, found);

found = await edited(main, '(define (twice length)', '(define (twice length)\n  (define half (/ length 2))');
check('a definition inside a body, which the engine does not read', codes(found) === 'inner-define', found);
actions = await c.request('textDocument/codeAction', { textDocument: { uri: uri(main) }, range: found[0].range, context: { diagnostics: found } });
check('... and a fix binds the name with a let around the rest',
  actions.length === 1 && applied(text[main], actions[0].edit.changes[uri(main)]).includes('(define (twice length)\n  (let ((half (/ length 2)))\n  (* 2 length)))'), actions);
found = await edited(main, '\n  (define half (/ length 2))', '');
// ... and with markup before the head, behind it, and before the name: the
// same problem, and the names it binds are bound for the rest of the body
found = await edited(main, '(define (twice length)\n  (* 2 length))', '(define (twice length)\n  (<!-- a half --> define <!-- its name --> half (/ length 2))\n  (* 4 half))');
check('a definition inside a body with a comment before its head is the same problem, and its name is bound behind it',
  codes(found) === 'inner-define' && found[0].severity === 1 && found[0].range.start.character === 2, found);
actions = await c.request('textDocument/codeAction', { textDocument: { uri: uri(main) }, range: found[0].range, context: { diagnostics: found } });
check('... and the fix binds the name and keeps the comments',
  actions.length === 1 && applied(text[main], actions[0].edit.changes[uri(main)]).includes('(define (twice length)\n  (let ((<!-- a half --> <!-- its name --> half (/ length 2)))\n  (* 4 half)))'), actions);
found = await edited(main, '(<!-- a half --> define <!-- its name --> half (/ length 2))', '( ; a half\n   define ; its name\n   half (/ length 2))');
actions = await c.request('textDocument/codeAction', { textDocument: { uri: uri(main) }, range: found[0].range, context: { diagnostics: found } });
check('... those behind a semicolon too',
  codes(found) === 'inner-define' && actions.length === 1 && applied(text[main], actions[0].edit.changes[uri(main)]).includes('(let ((; a half\n   ; its name\n   half (/ length 2)))\n  (* 4 half)))'), actions);
found = await edited(main, '( ; a half\n   define ; its name\n   half (/ length 2))\n  (* 4 half)', '(<!-- a part --> define (<!-- its name --> half by) (<!-- inside --> define two 2) (/ by two))\n  (* 4 (half length))');
check('... a procedure defined so binds its name and its arguments, and one inside it is a problem of its own',
  codes(found) === 'inner-define inner-define' && found.every(d => d.severity === 1), found);
{
  const outer = found.filter(d => d.range.start.character === 2);
  actions = await c.request('textDocument/codeAction', { textDocument: { uri: uri(main) }, range: outer[0]?.range ?? found[0].range, context: { diagnostics: outer } });
  check('... and the fix makes a lambda of it',
    actions.length === 1 && applied(text[main], actions[0].edit.changes[uri(main)]).includes('(letrec ((<!-- a part --> <!-- its name --> half (lambda ( by) (<!-- inside --> define two 2) (/ by two))))\n  (* 4 (half length))))'), actions);
}
found = await edited(main, '(<!-- a part --> define (<!-- its name --> half by) (<!-- inside --> define two 2) (/ by two))\n  (* 4 (half length))', '(* 2 length)');
check('... and the file is what it was', text[main] === readFileSync(join(data, 'main.dsl'), 'utf8') && found.length === 0, found);
found = await edited(main, '(define %body-size% 10pt)', '(define %body-size% 10pt)\n(define %body-size% 11pt)');
check('a name defined twice in one specification is the error the engine makes of it',
  codes(found) === 'defined-twice' && found[0].severity === 1 && found[0].relatedInformation[0].location.range.start.line === 9, found);
found = await edited(main, '\n(define %body-size% 11pt)', '');
found = await edited(main, ';; Twice a length.', '(define (never-asked) 1)\n\n;; Twice a length.');
check('a definition nothing uses is a hint', codes(found) === 'unused' && found[0].severity === 4 && found[0].tags[0] === 1, found);
actions = await c.request('textDocument/codeAction', { textDocument: { uri: uri(main) }, range: found[0].range, context: { diagnostics: found } });
check('... and a fix removes it', actions.length === 1 && applied(text[main], actions[0].edit.changes[uri(main)]) === readFileSync(join(data, 'main.dsl'), 'utf8'), actions);
found = await edited(main, '(define (never-asked) 1)\n\n', '');
found = await edited(main, '&rules;', '&rulez;');
check('an entity nothing declares (and what only its file used is not used any more)', codes(found) === 'undeclared-entity unused' && found[0].range.start.line === 32, found);
found = await edited(main, '&rulez;', '&rules;');
found = await edited(main, 'use="library"', 'use="libary"');
check('a use that names no specification', codes(found) === 'unknown-use', found);
found = await edited(main, 'use="libary"', 'use="library"');
found = await edited(main, '(root\n', '(root\n  (begin 1)\n');
check('a form of the option -2', codes(found) === 'option-2' && found[0].severity === 2, found);
found = await edited(main, '(root\n  (begin 1)\n', '(root\n');
found = await edited(main, '(literal "fixture")', '(make rule (literal "fixture"))');
check('content in a class that takes none', codes(found) === 'atomic-content' && found[0].severity === 1 && found[0].range.start.character === 28 && found[0].range.end.character === 47, found);
found = await edited(main, '(make rule (literal "fixture"))', '(make rule orientation: \'horizontal)');
check('... and none where it has only characteristics', found.length === 0, found);
found = await edited(main, '(make rule orientation: \'horizontal)', '(literal "fixture")');
found = await edited(main, '(define (twice length)\n  (* 2 length))', '(define (twice length #!key (times 2) by)\n  (* times length))');
found = await edited(main, '(twice %body-size%)', '(twice %body-size% time: 3)');
check('a keyword argument a procedure of the stylesheet has not', codes(found) === 'no-keyword' && /"twice" has no keyword argument "time"/.test(found[0].message), found);
found = await edited(main, '(twice %body-size% time: 3)', '(twice %body-size% times: 3 by: 1)');
check('... and those it has', found.length === 0, found);
found = await edited(main, '(twice %body-size% times: 3 by: 1)', '(twice %body-size%)');
found = await edited(main, '(define (twice length #!key (times 2) by)\n  (* times length))', '(define (twice length)\n  (* 2 length))');
found = await edited(main, '(root\n', '(rot\n');
check('a first word that is no form at the top of a specification', codes(found) === 'unknown-form' && found[0].range.start.line === 21 && found[0].range.start.character === 1 && found[0].range.end.character === 4, found);
found = await edited(main, '(rot\n', '(root\n');
found = await edited(main, '(element doc\n', '(element doc (make paragraph))\n(element doc\n');
check('two rules of one pattern', codes(found) === 'same-pattern', found);
found = await edited(main, '(element doc (make paragraph))\n', '');
check('the main file is what it was', text[main] === readFileSync(join(data, 'main.dsl'), 'utf8') && found.length === 0, found);

// ---- the names that fit a place ------------------------------------------------
const offered = async (path, what, into, nth = 0) => labels(await c.request('textDocument/completion', c.at(path, ...place(text[path], what, into, nth))));
let offer = await offered(rules, '(make paragraph', 6);
check('after make: the classes', offer.includes('paragraph') && offer.includes('simple-page-sequence') && !offer.includes('car') && !offer.includes('font-size:'), offer.slice(0, 8));
offer = await offered(rules, '    font-size:', 4);
check('in a make of a paragraph: its characteristics and the inherited ones, with their colons',
  offer.includes('font-size:') && offer.includes('keep-with-next?:') && offer.includes('space-before:') && offer.includes('use:') && !offer.includes('left-header:'), offer.slice(0, 8));
offer = await offered(main, '    left-header:', 4);
check('in a make of a page sequence: its own', offer.includes('left-header:') && offer.includes('center-footer:') && !offer.includes('keep-with-next?:'), offer.slice(0, 8));
offer = await offered(main, "quadding: 'start", 11);
check('the values of a characteristic', offer.includes("'start") && offer.includes("'justify") && !offer.includes("'bold"), offer.slice(0, 8));
offer = await offered(rules, '(with-mode plain', 11);
check('after with-mode: the modes', offer.join(' ') === 'plain', offer);
offer = await offered(rules, '(heading-size 1)', 5);
check('a procedure of the main file, offered in the file it takes in', offer.includes('heading-size') && !offer.includes('car'), offer);
offer = await offered(rules, '(library-space)', 5);
check('a procedure of the external specification', offer.join(' ') === 'library-space', offer);
offer = await offered(main, '(= level 1)', 5);
check('a name bound in the expression around, and no form where no form can stand', offer.includes('level') && offer.includes('length') && !offer.includes('let'), offer.slice(0, 6));
offer = await offered(main, '(- base 2pt)', 5);
check('... and one a let binds', offer.includes('base'), offer);
offer = await offered(main, '2pt', 1);
check('behind a number: the units', offer.includes('2pt') && offer.includes('2pica') && offer.includes('2cm'), offer);
offer = await offered(main, '&rules;', 1);
check('behind an ampersand: the entities', offer.includes('&rules;') && offer.includes('&library;'), offer);
found = await edited(main, '(literal "fixture")', '(literal (string #\\sp))');
offer = await offered(main, '#\\sp', 4);
check('named characters', offer.includes('#\\space'), offer.slice(0, 5));
found = await edited(main, '(literal (string #\\sp))', '(literal "fixture")');
found = await edited(main, '(root\n', '(d\n(root\n');
let result = await c.request('textDocument/completion', c.at(main, ...place(text[main], '(d\n', 2)));
check('at the top: the forms, and whole rules to fill in',
  labels(result).includes('define') && labels(result).includes('default') && result.items.some(i => i.label === 'define procedure' && i.insertTextFormat === 2), labels(result).slice(0, 8));
found = await edited(main, '(d\n(root\n', '(root\n');

// ---- what a name is ---------------------------------------------------------------
const hover = async (path, what, into, nth = 0) => {
  const h = await c.request('textDocument/hover', c.at(path, ...place(text[path], what, into, nth)));
  return h ? h.contents.value : '';
};
let said = await hover(main, '(twice %body-size%)', 2);
check('a procedure of the stylesheet: how it is written, the comment above it, where it stands',
  said.includes('(define (twice length) ...)') && said.includes('Twice a length.') && said.includes('main.dsl, line 13'), said);
said = await hover(rules, '(library-space)', 3);
check('... one of the external specification', said.includes('A space the library gives.') && said.includes('lib.dsl'), said);
said = await hover(main, '%body-size%\n    quadding', 2);
check('a variable: the definition that counts, the main file\'s', said.includes('(define %body-size% 10pt)') && said.includes('main.dsl'), said);
said = await hover(main, '(process-children)', 3);
check('a procedure of the engine, with its arguments', said.includes('procedure of the engine, 0 arguments') && said.length > 60, said);
said = await hover(rules, 'font-size:', 2);
check('an inherited characteristic with its initial value', said.includes('inherited characteristic, a length, initially `10pt`'), said);
said = await hover(rules, 'keep-with-next?:', 2);
check('a characteristic that is not inherited', said.includes('not inherited'), said);
said = await hover(rules, 'paragraph', 2);
check('a flow object class with its own characteristics', said.includes('flow object class') && said.includes('`keep-with-next?:`'), said);
said = await hover(rules, '(make', 2);
check('a form of the language', said.includes('form of the language'), said);
said = await hover(main, 'base\n', 1);
check('a name bound in the expression', said.includes('bound in this expression, line 17'), said);

let help = await c.request('textDocument/signatureHelp', c.at(rules, ...place(text[rules], '(heading-size 1)', 14)));
check('the arguments of a call, as the definition writes them', help && help.signatures[0].label === '(heading-size level)' && help.activeParameter === 0, help);
found = await edited(main, '(literal "fixture")', '(literal (substring "fixture" 1 ))');
help = await c.request('textDocument/signatureHelp', c.at(main, ...place(text[main], '"fixture" 1 )', 12)));
check('... of a procedure of the engine, and which one is being written', help && /^\(substring argument1 argument2 argument3\)$/.test(help.signatures[0].label) && help.activeParameter === 2, help);
found = await edited(main, '(literal (substring "fixture" 1 ))', '(literal "fixture")');

// ---- where a name is defined and used ---------------------------------------------
const where = async (method, path, what, into, nth = 0, more = {}) => c.request(method, c.at(path, ...place(text[path], what, into, nth), more));
let places = await where('textDocument/definition', rules, '(heading-size 1)', 3);
check('the definition of a procedure, in another file', places.length === 1 && places[0].uri === uri(main) && places[0].range.start.line === 15 && places[0].range.start.character === 9, places);
places = await where('textDocument/definition', rules, '(library-space)', 3);
check('... in the external specification', places.length === 1 && places[0].uri === uri(lib) && places[0].range.start.line === 6, places);
places = await where('textDocument/definition', main, '(= level 1)', 4);
check('of a bound name: where it is bound', places.length === 1 && places[0].range.start.line === 15 && places[0].range.start.character === 22, places);
places = await where('textDocument/definition', rules, '(with-mode plain', 12);
check('of a mode', places.length === 1 && places[0].uri === uri(rules) && places[0].range.start.line === 13, places);
places = await where('textDocument/definition', main, '&rules;', 3);
check('of an entity: its declaration', places.length === 1 && places[0].range.start.line === 1, places);
places = await where('textDocument/definition', main, '%body-size%\n    quadding', 3);
check('of a name two specifications define: the one the engine takes', places.length === 1 && places[0].uri === uri(main) && places[0].range.start.line === 9, places);
places = await where('textDocument/references', main, '(define %body-size%', 10, 0, { context: { includeDeclaration: true } });
check('every place of a name, in every file of the specification', places.length === 4 && places.filter(p => p.uri === uri(lib)).length === 1, places);
places = await where('textDocument/references', main, '(define %body-size%', 10, 0, { context: { includeDeclaration: false } });
check('... without the definitions', places.length === 2, places);
places = await where('textDocument/references', rules, "(mode plain", 7, 0, { context: { includeDeclaration: true } });
check('the places of a mode', places.length === 2, places);
places = await where('textDocument/documentHighlight', main, 'base\n', 1);
check('the places of a bound name in its file, the one that binds it marked', places.length === 3 && places.filter(p => p.kind === 3).length === 1, places);
places = await where('textDocument/implementation', rules, '"em"', 2);
check('the rules for an element named in a string', places.length === 1 && places[0].range.start.line === 14, places);
places = await where('textDocument/implementation', rules, '(doc p)', 5);
check('... and in a pattern', places.length === 1 && places[0].range.start.line === 8, places);

// ---- who calls whom ---------------------------------------------------------------------
let items = await c.request('textDocument/prepareCallHierarchy', c.at(rules, ...place(text[rules], '(heading-size 1)', 3)));
check('a procedure asked for its calls: its definition', items.length === 1 && items[0].name === 'heading-size' && items[0].uri === uri(main) && items[0].selectionRange.start.line === 15, items);
let callers = await c.request('callHierarchy/incomingCalls', { item: items[0] });
check('who calls it: a rule of another file', callers.length === 1 && callers[0].from.name === 'element title' && callers[0].from.uri === uri(rules)
  && callers[0].fromRanges.length === 1 && callers[0].fromRanges[0].start.line === 3, callers);
let called = await c.request('callHierarchy/outgoingCalls', { item: items[0] });
check('whom it calls: what the stylesheet defines, and not what the engine has', called.map(o => o.to.name).join(' ') === 'twice %body-size%' && called[0].fromRanges[0].start.line === 16, called);
called = await c.request('callHierarchy/outgoingCalls', { item: callers[0].from });
check('... and a rule: across the files and into the library', called.map(o => o.to.name).join(' ') === 'heading-size', called);

// ---- another name for a name --------------------------------------------------------
let rename = await where('textDocument/rename', main, '(twice %body-size%)', 2, 0, { newName: 'double' });
check('a procedure renamed where it is defined and where it is used',
  applied(text[main], rename.changes[uri(main)]) === text[main].replaceAll('twice', 'double') && Object.keys(rename.changes).length === 1, rename);
rename = await where('textDocument/rename', rules, '(heading-size 1)', 2, 0, { newName: 'size-of-heading' });
check('... across the files', Object.keys(rename.changes).length === 2
  && applied(text[rules], rename.changes[uri(rules)]).includes('(size-of-heading 1)') && applied(text[main], rename.changes[uri(main)]).includes('(define (size-of-heading level)'), rename);
rename = await where('textDocument/rename', main, 'base\n', 1, 0, { newName: 'b' });
check('a bound name, in its expression only', rename.changes[uri(main)].length === 3 && applied(text[main], rename.changes[uri(main)]).includes('(let ((b (twice %body-size%)))'), rename);
const refused = async (path, what, into, newName) => where('textDocument/rename', path, what, into, 0, { newName }).then(() => '', e => e.message);
check('refused: a name of the engine', /engine's/.test(await refused(main, '(process-children)', 3, 'x')), await refused(main, '(process-children)', 3, 'x'));
check('refused: a name the specification has already', /defines this name already/.test(await refused(main, '(twice %body-size%)', 2, 'heading-size')));
check('refused: a name of the engine as the new one', /engine has this name/.test(await refused(main, '(twice %body-size%)', 2, 'car')));
check('refused: what is no name', /no name of the expression language/.test(await refused(main, '(twice %body-size%)', 2, 'two words')));
check('refused: a bound name the expression already binds', /binds this name already/.test(await refused(main, 'base\n', 1, 'level')));
check('refused: a bound name that would hide what the expression uses', /would hide/.test(await refused(main, 'base\n', 1, 'twice')));
check('refused: a name for a procedure that an expression using it binds itself', /binds the new one itself/.test(await refused(main, '(twice %body-size%)', 2, 'base')));
let prepared = await where('textDocument/prepareRename', main, '(twice %body-size%)', 2);
check('what will be renamed is said before', prepared.start.character === 15 && prepared.end.character === 20, prepared);

// ---- the outline ---------------------------------------------------------------------
let outline = await c.request('textDocument/documentSymbol', { textDocument: { uri: uri(main) } });
check('the outline of the main file', outline.map(s => s.name).join(' | ') === '%body-size% | twice | heading-size | root | element doc', outline.map(s => s.name));
outline = await c.request('textDocument/documentSymbol', { textDocument: { uri: uri(rules) } });
check('a mode holds its rules', outline.map(s => s.name).join(' | ') === 'element title | element (doc p) | mode plain' && outline[2].children[0].name === 'element em', outline);
let symbols = await c.request('workspace/symbol', { query: 'space' });
check('the definitions of every file by a part of their name', symbols.map(s => s.name).join(' ') === 'library-space', symbols);
let folds = await c.request('textDocument/foldingRange', { textDocument: { uri: uri(main) } });
check('forms fold', folds.some(f => f.startLine === 15 && f.endLine === 19) && folds.some(f => f.startLine === 0 && f.endLine === 3), folds);
let selection = await c.request('textDocument/selectionRange', { textDocument: { uri: uri(main) }, positions: [{ line: 17, character: 12 }] });
let chain = [];
for (let s = selection[0]; s; s = s.parent) chain.push(`${s.range.start.line}:${s.range.start.character}`);
check('the expressions around a place, each inside the next', chain.join(' ') === '17:11 17:8 17:4 16:2 15:0', chain);

let tokens = await c.request('textDocument/semanticTokens/full', { textDocument: { uri: uri(main) } });
const types = started.capabilities.semanticTokensProvider.legend.tokenTypes;
const seen = {};
{
  let line = 0, column = 0;
  const lines = text[main].split('\n');
  for (let i = 0; i < tokens.data.length; i += 5) {
    line += tokens.data[i];
    column = tokens.data[i] ? tokens.data[i + 1] : column + tokens.data[i + 1];
    seen[`${lines[line].slice(column, column + tokens.data[i + 2])}@${line}`] = types[tokens.data[i + 3]] + (tokens.data[i + 4] ? '+' + tokens.data[i + 4] : '');
  }
}
check('names by what they are', seen['twice@12'] === 'function+1' && seen['length@12'] === 'parameter+1' && seen['length@13'] === 'parameter'
  && seen['*@13'] === 'function+2' && seen['define@12'] === 'keyword' && seen['simple-page-sequence@22'] === 'class+2' && seen['left-header:@23'] === 'property'
  && seen['%body-size%@28'] === 'variable' && seen['doc@26'] === 'type', seen);
tokens = await c.request('textDocument/semanticTokens/full', { textDocument: { uri: uri(rules) } });
check('... a mode among them', tokens.data.length > 0 && tokens.data.filter((v, i) => i % 5 === 3 && v === types.indexOf('namespace')).length === 2, tokens.data.length);

// ---- the indentation ---------------------------------------------------------------------
const flat = text[main].split('\n').map(l => /^\s*[<&\]]/.test(l) ? l : l.trimStart()).join('\n');
c.change(main, ++version, flat);
let edits = await c.request('textDocument/formatting', { textDocument: { uri: uri(main) }, options: { tabSize: 2, insertSpaces: true } });
check('a file without indentation gets the one it had', applied(flat, edits) === text[main], applied(flat, edits));
c.change(main, ++version, text[main]);
edits = await c.request('textDocument/formatting', { textDocument: { uri: uri(main) }, options: { tabSize: 2, insertSpaces: true } });
check('a file as it should be is left alone', edits.length === 0, edits);
const wild = text[main].replace('(define (twice length)\n  (* 2 length))',
  '(define (words)\n\t\t(string-append "one\n   two"\n"three"))\n<![CDATA[\n(define (less a b)\n      (< a b))\n]]>\n<!-- a comment\n      of two lines -->\n(define (twice length)\n(* 2 length))');
c.change(main, ++version, wild);
edits = await c.request('textDocument/formatting', { textDocument: { uri: uri(main) }, options: { tabSize: 2, insertSpaces: true } });
const tidy = applied(wild, edits);
check('what a string holds, markup, and what a marked section protects from markup: a line that begins in a string or in markup is left as it is',
  tidy.includes('(define (words)\n  (string-append "one\n   two"\n                 "three"))\n<![CDATA[\n(define (less a b)\n  (< a b))\n]]>\n<!-- a comment\n      of two lines -->\n(define (twice length)\n  (* 2 length))'), tidy);
check('no token is changed: the text without the white space its lines begin with is the same',
  tidy.split('\n').map(l => l.trimStart()).join('\n') === wild.split('\n').map(l => l.trimStart()).join('\n'));
c.change(main, ++version, tidy);
edits = await c.request('textDocument/formatting', { textDocument: { uri: uri(main) }, options: { tabSize: 2, insertSpaces: true } });
check('formatted again, nothing changes', edits.length === 0, edits);
c.change(main, ++version, flat);
edits = await c.request('textDocument/rangeFormatting', { textDocument: { uri: uri(main) }, range: { start: { line: 12, character: 0 }, end: { line: 14, character: 0 } }, options: { tabSize: 2, insertSpaces: true } });
check('a range: its lines and no others', edits.length === 1 && edits[0].range.start.line === 13 && edits[0].newText === '  ', edits);
edits = await c.request('textDocument/onTypeFormatting', { textDocument: { uri: uri(main) }, position: { line: 18, character: 0 }, ch: '\n', options: { tabSize: 2, insertSpaces: true } });
check('the line just begun', edits.length === 1 && edits[0].range.start.line === 18, edits);
// (a line that is empty is left so by the formatting of a range, and indented where it was just begun)
{
  const lines = text[main].split('\n'), at = lines.findIndex(l => l.startsWith('(element doc'));
  const opened = lines.slice(0, at + 1).concat(['', ...lines.slice(at + 1)]).join('\n');
  c.change(main, ++version, opened);
  edits = await c.request('textDocument/rangeFormatting', { textDocument: { uri: uri(main) }, range: { start: { line: at + 1, character: 0 }, end: { line: at + 1, character: 0 } }, options: { tabSize: 2, insertSpaces: true } });
  check('an empty line is left empty by the formatting of a range', at >= 0 && edits.length === 0, [at, edits]);
  edits = await c.request('textDocument/onTypeFormatting', { textDocument: { uri: uri(main) }, position: { line: at + 1, character: 0 }, ch: '\n', options: { tabSize: 2, insertSpaces: true } });
  check('... and indented where the Enter key has just begun it', edits.length === 1 && edits[0].range.start.line === at + 1 && edits[0].newText === '  ', edits);
  edits = await c.request('textDocument/onTypeFormatting', { textDocument: { uri: uri(main) }, position: { line: at + 1, character: 0 }, ch: ')', options: { tabSize: 2, insertSpaces: true } });
  check('... not behind another key', edits.length === 0, edits);
}
c.change(main, ++version, text[main]);
check('and the file is what it was', (await c.problemsOf(main)).length === 0, await c.problemsOf(main));

// ---- the names of the document type ------------------------------------------------------------
c.notify('workspace/didChangeConfiguration', { settings: { dsssl: { document: 'doc.xml', declaration: 'xml.dcl', engine: engine || 'dazzle', checkOnSave: false } } });
offer = await offered(main, '(element doc', 9);
check('after element: the elements of the document type of the configured document', offer.slice().sort().join(' ') === 'doc em p title', offer);
found = await edited(main, '(literal "fixture")', '(literal (attribute-string ""))');
offer = await offered(main, '(attribute-string ""))', 19);
check('in the string of attribute-string: its attributes, a parameter entity read', offer.slice().sort().join(' ') === 'align id role', offer);
found = await edited(main, '(literal (attribute-string ""))', '(literal "fixture")');
found = await edited(rules, '(element title', '(element titel');
check('a rule for an element the document type has not is a warning', codes(found) === 'unknown-element' && found[0].severity === 2, found);
found = await edited(rules, '(element titel', '(element title');

// ---- the traps of a stylesheet, and what the engine has beyond the standard ---------------------
// a document of its own, so that the fixture stays what it is
const traps = join(scratch, 'traps.dsl');
text[traps] = `<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY version "1.2">
]>
<!-- a head -- with dashes -->
(declare-flow-object-class element "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class gadget "UNREGISTERED::Nobody//Flow Object Class::gadget")
(declare-characteristic letter-spacing "UNREGISTERED::Dazzle//Characteristic::letter-spacing" 0pt)
(define debug (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))
(define (paragraph text) text)
(define (twice-as one other) (string-append one other))
(define size (actual-font-size))
(define plain (style space-before: 3pt font-size: 12pt))
;; see <xref>, AT&T and &version;
;; fine: a < b, a & b, K<![CDATA[&]]>R, <!-- closed -->, <!-- one -- -- two -->
(root
  (make simple-page-sequence
    font-size: 1pi line-spacing: 2pc start-indent: 1.5cm end-indent: 1e2pt
    use: plain
    (make scroll (literal "a <b> c" "v&version;" "AT&T" "caf\u00e9" "K<![CDATA[&]]>R"))
    (literal (number->string (node-list-length (children (current-node)))))
    (make element gi: "x" bogus: 1 letter-spacing: 1pt (literal (debug size 2)))
    (make gadget anything: 1)
    (make paragraph font-size: (inherited-font-size) (literal (number->string (inherited-font-size))) (literal (inherited-attribute-string "x")))
    (literal (if (char-ci=? #\\a) "one" <![CDATA[(if (char<? #\\a #\\b) "other" "<b>")]]> (if (string<? "a" "b") "third" "")))
    (make display-group keep-with-next: #t)
    (literal (twice-as "a" <![CDATA[ "<b>" ]]>) (twice-as <!-- the first --> "a" "b") (twice-as "a" <![CDATA[ "<b>" ]]> "c"))
    (vector-ref (vector 1 2) 0)))
(define-language latin
  (collate (symbol a) (order (a)))
  (toupper (#\\a #\\A)))
`;
writeFileSync(traps, text[traps]);
c.open(traps, text[traps]);
found = await c.problemsOf(traps);
const trapped = found.filter(d => d.severity < 4).map(d => `${d.code}@${d.range.start.line + 1}/${d.severity}`).sort().join(' ');
check('each trap by its code, at its line, as heavy as the engine takes it',
  trapped === ['arguments@21/1', 'arguments@24/1', 'arguments@26/1', 'comment-dashes@4/1', 'hidden-class@23/1', 'hides-class@9/2', 'markup-in-code@24/1', 'markup-in-comment@13/1', 'markup-in-comment@13/1', 'markup-in-comment@13/2',
    'markup-in-string@19/1', 'markup-in-string@19/1', 'no-characteristic@21/2', 'non-ascii@19/3', 'option-2@17/2', 'option-2@25/2', 'option-2@27/2', 'option-2@27/2', 'reader-outside@11/2', 'reader-outside@23/2',
    'root-children@20/2', 'style-not-inherited@12/2', 'unknown-extension@6/3', 'unknown-unit@17/1'].sort().join(' '), trapped);
const trap = code => found.find(d => d.code === code);
const fixed = async code => {
  const d = trap(code);
  const fixes = await c.request('textDocument/codeAction', { textDocument: { uri: uri(traps) }, range: d.range, context: { diagnostics: [d] } });
  return fixes.length === 1 ? applied(text[traps], fixes[0].edit.changes[uri(traps)]) : JSON.stringify(fixes);
};
check('markup in a string: its first character by its number', (await fixed('markup-in-string')).includes('(literal "a \\U-003C;b> c" '), await fixed('markup-in-string'));
check('a character beyond ASCII in a string: by its number', (await fixed('non-ascii')).includes('"caf\\U-00E9;"'), await fixed('non-ascii'));
check('the children of the root: the element of the document asked for', (await fixed('root-children')).includes("(node-list-length (node-property 'document-element (current-node)))"), await fixed('root-children'));
{
  const d = found.find(x => x.code === 'option-2' && x.range.start.line === 24);
  const fixes = await c.request('textDocument/codeAction', { textDocument: { uri: uri(traps) }, range: d.range, context: { diagnostics: [d] } });
  check('a keyword without the question mark only the option -2 leaves out', fixes.length === 1 && applied(text[traps], fixes[0].edit.changes[uri(traps)]).includes('(make display-group keep-with-next?: #t)'), [d, fixes]);
}
{
  // (the two ends of a marked section around a string, and a comment, are no arguments)
  const counted = found.filter(d => d.code === 'arguments' && d.range.start.line === 25);
  check('markup between the arguments of a call is none of them: two are two, with a marked section or a comment among them, and three are one too many',
    counted.length === 1 && /"twice-as" takes 2 arguments, here are 3/.test(counted[0].message) && counted[0].range.start.character > 80, counted);
  help = await c.request('textDocument/signatureHelp', c.at(traps, ...place(text[traps], '<![CDATA[ "<b>" ]]>) (twice-as', 12)));
  check('... and behind the beginning of the section the caret is in the second', help && help.activeParameter === 1, help);
}
check('a unit others write for the pica', (await fixed('unknown-unit')).includes('font-size: 1pica line-spacing: 2pc'), await fixed('unknown-unit'));
check('what the definition that hides a class says, and the make it hides it from',
  /hides the flow object class "paragraph"/.test(trap('hides-class').message) && /the definition in traps\.dsl, line 9, hides the class/.test(trap('hidden-class').message), [trap('hides-class'), trap('hidden-class')]);
found = await edited(traps, '(make paragraph font-size:', '(make sequence font-size:');
check('with no make of the class left, the definition that hides it is a note', found.find(d => d.code === 'hides-class').severity === 3 && !found.some(d => d.code === 'hidden-class'), found.filter(d => /class/.test(d.code)));

said = await hover(traps, '"UNREGISTERED::James Clark//Flow Object Class::element"', 9);
check('a public identifier: what the engine binds to it, under which backend, with what it takes',
  /flow object class of an extension, bound under -t sgml, -t xml/.test(said) && said.includes('`gi:`') && said.includes('`attributes:`'), said);
said = await hover(traps, 'letter-spacing: 1pt', 3);
check('a characteristic declared by one: its kind and its backend', /characteristic of an extension, a length, read under -t pdf/.test(said) && said.includes('(declare-characteristic letter-spacing'), said);
said = await hover(traps, '(debug size 2)', 2);
check('a procedure bound by external-procedure', /procedure of an extension, 1 argument/.test(said), said);
help = await c.request('textDocument/signatureHelp', c.at(traps, ...place(text[traps], '(debug size 2)', 7)));
check('... and its arguments', help && help.signatures[0].label === '(debug argument1)', help);
result = await c.request('textDocument/completion', c.at(traps, ...place(text[traps], '"UNREGISTERED::Dazzle//Characteristic::letter-spacing"', 15)));
check('in a declare-characteristic: the identifiers of the characteristics, each as the whole text of the string',
  result.items.length === 42 && result.items.some(i => i.label === 'UNREGISTERED::Dazzle//Characteristic::page-number-once?' && /read under -t pdf/.test(i.detail))
    && result.items.some(i => i.label === 'UNREGISTERED::Dazzle//Characteristic::break-after-chars' && /a string, read under -t pdf/.test(i.detail))
    && result.items.some(i => i.label === 'UNREGISTERED::Dazzle//Characteristic::break-before-chars' && /a string, read under -t pdf/.test(i.detail))
    && result.items.some(i => i.label === 'UNREGISTERED::Dazzle//Characteristic::word-wrap-char' && /a character, or #f, read under -t pdf/.test(i.detail))
    && result.items.some(i => i.label === 'UNREGISTERED::Dazzle//Characteristic::footnote-separator-length' && /a length, read under -t pdf/.test(i.detail)
    && i.textEdit.newText === i.label && i.textEdit.range.start.character === 40 && i.textEdit.range.end.character === 92), result.items.slice(0, 2));
result = await c.request('textDocument/completion', c.at(traps, ...place(text[traps], '"UNREGISTERED::James Clark//Flow Object Class::element"', 1)));
check('in a declare-flow-object-class: those of the classes', result.items.length === 12 && labels(result).includes('UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote')
  && labels(result).includes('UNREGISTERED::Dazzle//Flow Object Class::file-copy'), labels(result));
result = await c.request('textDocument/completion', c.at(traps, ...place(text[traps], '"UNREGISTERED::James Clark//Procedure::debug"', 1)));
check('in an external-procedure: the procedures, the standard\'s among them',
  labels(result).includes('UNREGISTERED::James Clark//Procedure::if-first-page') && labels(result).includes('ISO/IEC 10179:1996//Procedure::car'), result.items.length);
offer = await offered(traps, '(make element gi: "x" bogus: 1', 22);
check('in a make of a declared class: what the engine takes for it', offer.includes('gi:') && offer.includes('attributes:') && offer.includes('letter-spacing:') && !offer.includes('left-header:'), offer.slice(0, 8));
offer = await offered(traps, '(make scroll', 6);
check('after make: no identifier among the classes', offer.includes('element') && offer.includes('gadget') && !offer.some(l => /UNREGISTERED/.test(l)), offer.filter(l => /UNREG|element|gadget/.test(l)));
offer = await offered(traps, '(collate (symbol', 2);
check('in a define-language: what a language is said with', offer.join(' ') === 'collate', offer);
offer = await offered(traps, '(toupper (', 1);
check('... all of it', offer.slice().sort().join(' ') === 'collate tolower toupper', offer);
offer = await offered(traps, '(symbol a)', 1);
check('... and in its collate', offer.slice().sort().join(' ') === 'element order symbol', offer);
said = await hover(traps, '(char-ci=? #\\a)', 3);
check('a comparison the prolog makes out of another procedure', /procedure of the engine, 2 arguments/.test(said) && /prolog/.test(said), said);

// Markup is no datum: a comment or the two ends of a marked section may stand
// wherever white space may, and every walk of the study steps over it --
// behind the head of a form, as the first thing in a list, between a keyword
// and its value, among bindings and formal arguments.
{
  const marked = join(scratch, 'marked.dsl');
  text[marked] = `<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet><style-specification>
(define <!-- what it is --> (twice <!-- its one argument --> n) (* 2 n))
(define <![CDATA[ half ]]> (lambda <!-- the formal arguments --> (n) (/ n 2)))
(define (<!-- a name behind a comment --> sized #!optional (<!-- with a default --> by 1))
  (let <!-- the bindings --> (<!-- the first --> (<!-- its name --> a 1) (b 2))
    (let* (<![CDATA[ (c a) ]]> (d c))
      (letrec (<!-- sees itself --> (e (lambda (k) (if (= k 0) 0 (e (- k 1))))))
        (+ a b c d by (e 2))))))
(define (worded kind)
  (case <!-- the key --> kind
    (<!-- the first clause --> (1) "one")
    (else <!-- what is left --> "more")))
(root
  (make simple-page-sequence
    font-size: <![CDATA[ (* 1pt (twice (half (sized)))) ]]>
    (make paragraph quadding: <!-- where --> 'center (literal (worded 1)))))
</style-specification></style-sheet>
`;
  writeFileSync(marked, text[marked]);
  c.open(marked, text[marked]);
  const said_of = await c.problemsOf(marked);
  check('markup behind the head of a form, first in a list, between a keyword and its value, among bindings and formal arguments: every name is the name it is',
    said_of.length === 0, said_of.map(d => `${d.code}@${d.range.start.line + 1}: ${d.message}`));
  const defined = await c.request('textDocument/documentSymbol', { textDocument: { uri: uri(marked) } });
  check('... the definitions behind markup are definitions', defined.map(s => s.name).join(' ') === 'twice half sized worded root' || defined.map(s => s.name).slice(0, 4).join(' ') === 'twice half sized worded', defined.map(s => s.name));
  help = await c.request('textDocument/signatureHelp', c.at(marked, ...place(text[marked], '(twice (half', 7)));
  check('... with their formal arguments, as they are written', help && help.signatures[0].label === '(twice <!-- its one argument --> n)', help);
  help = await c.request('textDocument/signatureHelp', c.at(marked, ...place(text[marked], '(half (sized', 6)));
  check('... a lambda behind a marked section too', help && help.signatures[0].label === '(half n)', help);
  help = await c.request('textDocument/signatureHelp', c.at(marked, ...place(text[marked], '(sized)))) ]]>', 6)));
  check('... and an optional argument whose name stands behind a comment', help && help.signatures[0].label === '(sized #!optional (<!-- with a default --> by 1))', help);
  const among = await c.request('textDocument/references', { ...c.at(marked, ...place(text[marked], '(c a) ]]>', 3)), context: { includeDeclaration: true } });
  check('... a variable bound in a list that begins with a comment is found where it is used', among.length === 3 && among.every(r => r.uri === uri(marked)), among);
  c.notify('textDocument/didClose', { textDocument: { uri: uri(marked) } });
  rmSync(marked);
}

// ... and BEFORE the head of a form: `(<!-- what it is --> define ...)` is a
// definition, and whatever asks what a form is passes over the markup too --
// the problems and where they are said, the outline, the arguments of a
// call, what is offered in a `make`, and the indentation.
{
  const headed = join(scratch, 'headed.dsl');
  text[headed] = `<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet><style-specification>
(<!-- a definition --> define (twice n) (* 2 n))
(<!-- used later --> define (later) (no-such-thing 1))
(<!-- no form of the engine --> frobnicate 1)
(<!-- a rule --> element doc
  (<!-- what it makes --> make simple-page-sequence
    (<!-- a paragraph --> make paragraph quadding: <!-- where --> 'centre
      (<!-- a call --> twice 5)
      (<!-- its children --> process-node-list (children <!-- of this --> (current-node))))))
(<!-- the root --> root (<!-- them --> process-node-list (children <!-- of the root --> (current-node))))
</style-specification></style-sheet>
`;
  // the same without the markup: what is said of the one is said of the other
  const bare = join(scratch, 'bare.dsl');
  text[bare] = text[headed].replace(/<!-- [^>]* --> /g, '');
  const answers = {};
  for (const path of [headed, bare]) {
    writeFileSync(path, text[path]);
    c.open(path, text[path]);
    const lines = text[path].split('\n');
    const said_of = await c.problemsOf(path);
    const outline = await c.request('textDocument/documentSymbol', { textDocument: { uri: uri(path) } });
    const called = await c.request('textDocument/signatureHelp', c.at(path, ...place(text[path], 'twice 5)', 6)));
    const offered = await c.request('textDocument/completion', c.at(path, ...place(text[path], 'make paragraph quadding', 15)));
    const classes = await c.request('textDocument/completion', c.at(path, ...place(text[path], 'make simple-page-sequence', 5)));
    const edits = await c.request('textDocument/formatting', { textDocument: { uri: uri(path) }, options: { tabSize: 2, insertSpaces: true } });
    answers[path] = {
      problems: said_of.map(d => `${d.code}/${d.severity}@${d.range.start.line + 1} ${lines[d.range.start.line].slice(d.range.start.character, d.range.end.character).replace(/<!-- [^>]* --> /g, '')}`).sort(),
      outline: outline.map(s => `${s.name}:${s.kind}`),
      called: called && `${called.signatures[0].label} ${called.activeParameter}`,
      keywords: offered.items.filter(i => /:$/.test(i.label)).length,
      classes: classes.items.length,
      edits: edits.length,
    };
    c.notify('textDocument/didClose', { textDocument: { uri: uri(path) } });
    rmSync(path);
  }
  const with_markup = answers[headed], without = answers[bare];
  check('markup before the head of a form: the problems of the stylesheet are those it has without the markup, each at the name it is about',
    with_markup.problems.join('; ') === without.problems.join('; ')
      && without.problems.join('; ') === 'no-value/1@8 centre; root-children/2@11 (children (current-node)); unknown-form/1@5 frobnicate; unknown-name/2@4 no-such-thing; unused/4@4 later',
    with_markup.problems);
  check('... the outline names the rule by its pattern', with_markup.outline.join(' | ') === 'twice:12 | later:12 | element doc:24 | root:24', with_markup.outline);
  check('... a call shows the formal arguments of what is called', with_markup.called === '(twice n) 0' && without.called === with_markup.called, with_markup.called);
  check('... a make offers the characteristics of its class, and the place behind make the classes',
    with_markup.keywords > 100 && with_markup.keywords === without.keywords && with_markup.classes === without.classes && with_markup.classes < 100, [with_markup.keywords, without.keywords, with_markup.classes, without.classes]);
  check('... and the file is indented as it stands', with_markup.edits === 0 && without.edits === 0, [with_markup.edits, without.edits]);
}

// a file without a document type declaration that nothing takes in is not read as SGML
const raw = join(scratch, 'raw.dsl');
text[raw] = ';; raw: <b> and AT&T are themselves here\n(root (make simple-page-sequence (literal "<b>bold</b>, AT&T")))\n';
writeFileSync(raw, text[raw]);
c.open(raw, text[raw]);
check('where a file is read as expressions alone, nothing is markup', (await c.problemsOf(raw)).filter(d => /markup/.test(d.code)).length === 0, await c.problemsOf(raw));
c.notify('textDocument/didClose', { textDocument: { uri: uri(raw) } });
c.notify('textDocument/didClose', { textDocument: { uri: uri(traps) } });
rmSync(raw);
rmSync(traps);
found = await c.problemsOf(main);

// ---- the protocol -----------------------------------------------------------------------------
check('a request the server has no answer for is answered with nothing', await c.request('textDocument/inlayHint', { textDocument: { uri: uri(main) } }) === null);
check('... and one that is none of a document', await c.request('workspace/willRenameFiles', {}) === null);
c.notify('$/setTrace', { value: 'off' });
check('a notification it does not know is passed over', (await c.problemsOf(main)).length === 0);
c.notify('textDocument/didClose', { textDocument: { uri: uri(lib) } });
check('of a file that was closed nothing is said any more', (await c.problemsOf(lib)).length === 0);

// ---- a file nobody has open changes on the disk ---------------------------------------------
check('the editor was asked to tell of the files', c.asked.length === 1 && c.asked[0].method === 'client/registerCapability'
  && c.asked[0].params.registrations[0].method === 'workspace/didChangeWatchedFiles', c.asked);
writeFileSync(lib, text[lib].replace('(define (library-space)', '(define (library-gap)'));
c.notify('workspace/didChangeWatchedFiles', { changes: [{ uri: uri(lib), type: 2 }] });
found = await c.problemsOf(rules);
check('changed there, it is read again', codes(found) === 'unknown-name', found);
rmSync(lib);
c.notify('workspace/didChangeWatchedFiles', { changes: [{ uri: uri(lib), type: 3 }] });
found = await c.problemsOf(main);
check('gone, it is missed where it is named', codes(found) === 'missing-file' && found[0].range.start.line === 36, found);
writeFileSync(lib, text[lib]);
c.notify('workspace/didChangeWatchedFiles', { changes: [{ uri: uri(lib), type: 1 }] });
check('and back, all is well', (await c.problemsOf(main)).length === 0 && (await c.problemsOf(rules)).length === 0, [await c.problemsOf(main), await c.problemsOf(rules)]);

// ---- the engine's own verdict --------------------------------------------------------------------
if (engine) {
  writeFileSync(join(scratch, 'xml.dcl'), readFileSync(join(data, '..', '..', '..', 'upstream', 'pubtext', 'xml.dcl')));
  found = await edited(rules, "font-weight: 'bold", 'font-weight: "bold"');
  check('what only the engine knows is no problem while it is typed', found.length === 0, found);
  writeFileSync(rules, text[rules]);
  said = await c.request('workspace/executeCommand', { command: 'dsssl.check', arguments: [uri(rules)] });
  found = await c.problemsOf(rules);
  check('the engine run on the document says it at its place', /the engine said one thing/.test(said) && found.length === 1 && found[0].source === 'dazzle'
    && /invalid value for "font-weight" characteristic/.test(found[0].message) && found[0].range.start.line === 4 && found[0].severity === 1, [said, found]);
  check('... and the editor is told', c.messages.length === 1 && c.messages[0] === said, c.messages);
  found = await edited(rules, 'font-weight: "bold"', "font-weight: 'bold");
  writeFileSync(rules, text[rules]);
  said = await c.request('workspace/executeCommand', { command: 'dsssl.check', arguments: [uri(main)] });
  check('put right, it says nothing', /the engine said nothing/.test(said) && (await c.problemsOf(rules)).length === 0, said);
  said = await c.request('workspace/executeCommand', { command: 'dsssl.buildPdf', arguments: [uri(main)] });
  check('the PDF built beside the main file', /written: .*main\.dsl\.pdf/.test(said) && existsSync(main + '.pdf') && readFileSync(main + '.pdf').subarray(0, 5).toString() === '%PDF-', said);
  said = await c.request('workspace/executeCommand', { command: 'dsssl.buildFot', arguments: [uri(main)] });
  check('the flow object tree', existsSync(main + '.fot') && readFileSync(main + '.fot', 'utf8').includes('<simple-page-sequence'), said);
}

const code = await c.stop();
check('the server ends when it is told to', code === 0, code);

if (failed.length) {
  console.log(`dssslls-features: FAIL (${failed.length} of ${checks} checks)`);
  for (const f of failed) console.log('  ' + f.slice(0, 900));
  process.exit(1);
}
console.log(`dssslls-features: PASS (${checks} checks: problems as they are typed and their fixes; the traps of a file that is read as SGML first; what the engine has beyond the standard; completion; hover and the arguments of a call; definitions, references, calls and renaming across the files of a specification; the outline; folding, selection, names by meaning; indentation${engine ? "; the engine's own verdict, a PDF and a flow object tree" : ''})`);
