// A release, proven where nothing was built: the installation script of this
// system and the archive of one release, and then what a reader of the book
// does first.
//
//   node tests/release/proof.mjs <directory with the archive and its checksum> <scratch directory>
//
// It needs node and this file's neighbours -- the two installation scripts,
// the examples of the book's first chapter (book/examples/01-first-run), the
// language server's client and its fixture (tests/lsp) -- and nothing else
// of the repository: no Scaly, no source of the programs.
//
//   1. the installation script, with the directory as where the archive is
//      taken from (--from, -From) and a scratch directory as the user's
//      home: the programs lie under .dazzle there, the engine says the
//      version the archive's VERSION file says, and on Windows the user's
//      PATH names the directory
//   2. the commands of the first chapter, as the book prints them, with the
//      installed dazzle on the PATH and the installed xml.dcl beside the
//      files: what is written is what the book shows (a PDF: that it is one
//      and has a page). A command is started without a shell; one that
//      needs a shell (a pipe, a variable, a quote) is passed over by name
//   3. onsgmls reads the first document
//   4. dssslls --knowledge answers as JSON, with the engine's extensions
//   5. dssslls started as an editor starts it, spoken to over its standard
//      input and output: the problems of a stylesheet with three slips at
//      their places, the engine run from it on the document
//   6. the file names of Windows and line ends of two characters
//      (tests/lsp/names.mjs: on Windows with the system's own names, a
//      drive in every uri, and the engine started through cmd.exe)
//   7. the script's help, as a file and through a pipe; a second
//      installation at another place, taken away again without the first
//      one's programs or the catalog the engine laid out; and, but on
//      Windows, what the script says on a Mac with an Intel processor, for
//      which there are programs in older releases alone, and in a shell
//      that runs translated on Apple silicon
//   8. the script once more, to take it all away: nothing is left
//
// On Windows the engine ends its lines with two characters and may name
// itself with its file's extension; both are taken out before a text is
// held against the book's (and said in the last line).

import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync, existsSync, mkdirSync, cpSync, readdirSync, rmSync, mkdtempSync } from 'node:fs';
import { join, resolve, dirname, delimiter } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { Client } from '../lsp/client.mjs';

const [from, scratch_given] = process.argv.slice(2);
if (!from || !scratch_given) { console.log('usage: node tests/release/proof.mjs <directory with the archive> <scratch directory>'); process.exit(2); }
const root = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const windows = process.platform === 'win32';
const exe = windows ? '.exe' : '';
const scratch = resolve(scratch_given);
rmSync(scratch, { recursive: true, force: true });
const home = join(scratch, 'home');
mkdirSync(home, { recursive: true });
const prefix = join(home, '.dazzle'), bin = join(prefix, 'bin');

let checks = 0;
const failed = [];
function check(name, ok, detail) {
  checks++;
  if (!ok) failed.push(name + (detail !== undefined ? ': ' + (typeof detail === 'string' ? detail : JSON.stringify(detail)) : ''));
}
function ended() {
  if (failed.length) {
    console.log(`release-proof: FAIL (${failed.length} of ${checks} checks)`);
    for (const f of failed) console.log('  ' + f.slice(0, 2500));
    process.exit(1);
  }
}

// the environment of a user whose home is the scratch one; `more` is put
// before the PATH
function environment(more) {
  const env = { ...process.env, HOME: home, USERPROFILE: home, SP_ENCODING: 'utf-8' };
  for (const name of ['DAZZLE_PREFIX', 'DAZZLE_VERSION', 'DAZZLE_INSTALL_BASE', 'DAZZLE_UNINSTALL', 'DAZZLE_NO_MODIFY_PATH', 'SGML_CATALOG_FILES', 'SGML_SEARCH_PATH']) delete env[name];
  if (more) {
    const key = Object.keys(env).find(k => k.toUpperCase() === 'PATH') || 'PATH';
    env[key] = more + delimiter + (env[key] || '');
  }
  return env;
}
const text = bytes => bytes.toString().replace(/\r\n/g, '\n');
// a line of the engine without the way its program was named
const said = bytes => text(bytes).split('\n').map(l => l.replace(/^(?:[A-Za-z]:)?(?:[^:]*[\\/])?dazzle(?:\.exe)?:/i, 'dazzle:')).join('\n');

// ---- 1. the installation script ---------------------------------------------------------
function installer(...options) {
  return windows
    ? spawnSync('powershell.exe', ['-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-File', join(root, 'install.ps1'), ...options], { env: environment(), encoding: 'utf8' })
    : spawnSync('sh', [join(root, 'install.sh'), ...options], { env: environment(), encoding: 'utf8' });
}
const user_path = () => windows
  ? spawnSync('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command', "[Environment]::GetEnvironmentVariable('Path', 'User')"], { encoding: 'utf8' }).stdout.trim().split(';')
  : [];
let run = installer(windows ? '-From' : '--from', resolve(from));
const installed = (run.stdout || '') + (run.stderr || '');
check('the installation script ends with 0', run.status === 0, installed);
for (const program of ['dazzle', 'onsgmls', 'dssslls']) check(`${program} lies in the bin directory under the home directory`, existsSync(join(bin, program + exe)), existsSync(bin) ? readdirSync(bin) : installed);
for (const file of ['xml.dcl', 'LICENSE', 'VERSION', 'README.txt', join('dsssl', 'catalog'), join('dsssl', 'style-sheet.dtd')]) check(`${file} lies beside it`, existsSync(join(prefix, file)), existsSync(prefix) ? readdirSync(prefix) : installed);
check('nothing of the installation is left but what was installed', existsSync(prefix) && !readdirSync(prefix).some(n => n.startsWith('.install')), existsSync(prefix) && readdirSync(prefix));
if (windows) check('the user\'s PATH names the bin directory', user_path().includes(bin), user_path());
else check('the script says the line that puts the programs on the PATH', installed.includes(`export PATH="${bin}:$PATH"`) || installed.includes(`fish_add_path "${bin}"`), installed);
ended();

try {
  const stamp = readFileSync(join(prefix, 'VERSION'), 'utf8').split('\n')[0];   // dazzle <version> <day> <commit> for <system>
  const [, version, day, commit] = /^dazzle (\S+) (\S+) (\S+) for /.exec(stamp) || [];
  run = spawnSync('dazzle', ['-v'], { env: environment(bin), input: '' });
  check('the engine on the PATH says the version the archive names', said(run.stderr).split('\n')[0] === `dazzle:I: "dazzle" version "${version} ${day} ${commit}"`, [stamp, said(run.stderr).split('\n')[0], run.error && run.error.message]);

  // ---- 2. the first chapter of the book ------------------------------------------------------
  const example = join(root, 'book', 'examples', '01-first-run');
  const first = join(scratch, 'first-run');
  mkdirSync(first, { recursive: true });
  const inputs = readdirSync(example).filter(n => n !== 'expected');
  for (const n of inputs) cpSync(join(example, n), join(first, n), { recursive: true });
  cpSync(join(prefix, 'xml.dcl'), join(first, 'xml.dcl'));
  // The commands are the book's, and the book may come to write one that
  // needs a shell -- a pipe, a variable, a quoted blank, a second command.
  // Here a command is started WITHOUT a shell, the same way on five systems:
  // one that is a program of the release and plain words is run, any other
  // is passed over by name, with what it would have written.
  const commands = inputs.filter(n => n.endsWith('.cmd')).sort();
  const passed = [], unasked = new Set();
  let started = 0;
  for (const command of commands) {
    const base = command.slice(0, -4);
    const line = readFileSync(join(example, command), 'utf8').trim();
    const [name, ...args] = line.split(/\s+/);
    if (!['dazzle', 'onsgmls', 'dssslls'].includes(name) || /[^A-Za-z0-9_.,:=+\/@%\s-]/.test(line)) {
      passed.push(command);
      for (const word of [base + '.out', base + '.err', ...line.split(/[^A-Za-z0-9_.-]+/)]) unasked.add(word);
      continue;
    }
    started++;
    // nothing to read: a program that goes on to its standard input ends
    run = spawnSync(name, args, { cwd: first, env: environment(bin), input: '' });
    if (run.error) { check(`${command} starts`, false, run.error.message); continue; }
    if (run.stdout.length) writeFileSync(join(first, base + '.out'), run.stdout);
    if (run.stderr.length) writeFileSync(join(first, base + '.err'), run.stderr);
  }
  const made = readdirSync(first).filter(n => !inputs.includes(n) && n !== 'xml.dcl').sort();
  const expected = readdirSync(join(example, 'expected')).sort();
  for (const n of made) {
    if (n.endsWith('.pdf')) {
      const pdf = readFileSync(join(first, n));
      check(`${n} is a PDF with a page`, pdf.subarray(0, 5).toString() === '%PDF-' && /\/Type\s*\/Page[^s]/.test(pdf.toString('latin1')), pdf.subarray(0, 40).toString('latin1'));
    } else if (!expected.includes(n)) check(`${n} is expected`, false, text(readFileSync(join(first, n))).slice(0, 600));
    else {
      const got = n.endsWith('.err') ? said(readFileSync(join(first, n))) : text(readFileSync(join(first, n)));
      check(`${n} is as the book shows it`, got === readFileSync(join(example, 'expected', n), 'utf8'), got.slice(0, 900));
    }
  }
  for (const n of expected) if (!unasked.has(n)) check(`${n} was written`, made.includes(n), made);
  check('the PDF of the first chapter was written', made.includes('hello.pdf'), made);
  check('the first document of the book was set as the book shows it', made.includes('hello.fot') && expected.includes('hello.fot'), made);
  check('four commands of the first chapter or more are started as they stand', started >= 4, [started, passed]);
  if (passed.length) console.log(`release-proof: passed over, for they need a shell: ${passed.join(' ')}`);

  // ---- 3. the parser ----------------------------------------------------------------------------
  run = spawnSync('onsgmls', ['xml.dcl', 'hello.xml'], { cwd: first, env: environment(bin) });
  check('onsgmls reads the first document', run.status === 0 && /^\(note$/m.test(text(run.stdout)) && /^C$/m.test(text(run.stdout)), [run.status, text(run.stdout).slice(0, 300), text(run.stderr).slice(0, 300), run.error && run.error.message]);

  // ---- 4. what the language server knows --------------------------------------------------------
  run = spawnSync('dssslls', ['--knowledge'], { env: environment(bin), maxBuffer: 1 << 26 });
  let knowledge = null;
  try { knowledge = JSON.parse(run.stdout.toString()); } catch (e) { knowledge = null; }
  check('dssslls --knowledge answers as JSON: the names of the language and the engine\'s extensions',
    run.status === 0 && knowledge && knowledge.names.length > 900 && knowledge.extensions['flow-object-classes'].length >= 11 && knowledge.names.some(n => n.name === 'simple-page-sequence' && n.class),
    [run.status, run.error && run.error.message, knowledge && knowledge.names.length, text(run.stderr).slice(0, 300)]);

  // ---- 5. the server, as an editor starts it ----------------------------------------------------
  {
    const c = new Client(join(bin, 'dssslls' + exe), [], { cwd: first, env: environment(bin) });
    // a uri as the server writes it and as this system's node writes it are
    // one file: compared without the escapes and the case of a drive
    const plain = u => decodeURIComponent(u).toLowerCase();
    const of_file = name => { for (const [u, d] of c.problems) if (plain(u) === plain(pathToFileURL(join(first, name)).href)) return d; return null; };
    const turn = () => c.request('workspace/symbol', { query: '\u0000' });
    const started = await c.start(first, { document: 'hello.xml', declaration: 'xml.dcl', engine: 'dazzle', checkOnSave: false });
    check('the server names itself', started && started.serverInfo && started.serverInfo.name === 'dssslls', started && started.serverInfo);
    c.open(join(first, 'typo.dsl'), readFileSync(join(first, 'typo.dsl'), 'utf8'));
    await turn();
    let found = of_file('typo.dsl');
    check('the stylesheet with three slips has its problems at their places, as it is opened',
      found && found.some(d => d.code === 'unknown-class' && d.range.start.line === 3) && found.some(d => d.code === 'no-characteristic' && d.range.start.line === 4) && found.some(d => d.code === 'unclosed'), found);
    c.open(join(first, 'hello.dsl'), readFileSync(join(first, 'hello.dsl'), 'utf8'));
    await turn();
    found = of_file('hello.dsl');
    check('the stylesheet of the first run has none', found && found.length === 0, found);
    const hover = await c.request('textDocument/hover', c.at(join(first, 'hello.dsl'), 2, 25));
    check('a hover on a flow object class says what it is', hover && /flow object class/.test(JSON.stringify(hover.contents)), hover);
    let answer = await c.request('workspace/executeCommand', { command: 'dsssl.check', arguments: [pathToFileURL(join(first, 'hello.dsl')).href] });
    check('the engine started by the server says nothing of it', /the engine said nothing/.test(answer), answer);
    answer = await c.request('workspace/executeCommand', { command: 'dsssl.check', arguments: [pathToFileURL(join(first, 'typo.dsl')).href] });
    // (what the engine said is published behind the answer)
    await turn();
    found = (of_file('typo.dsl') || []).filter(d => d.source === 'dazzle');
    check('... and of the one with the slips what it says on a command line, at its places', /the engine said 3 things/.test(answer) && found.length === 3 && found.some(d => /is not the name of any flow object class/.test(d.message) && d.range.start.line === 3), [answer, found]);
    answer = await c.request('workspace/executeCommand', { command: 'dsssl.buildPdf', arguments: [pathToFileURL(join(first, 'hello.dsl')).href] });
    check('a PDF built from the editor lies beside the stylesheet', existsSync(join(first, 'hello.dsl.pdf')) && readFileSync(join(first, 'hello.dsl.pdf')).subarray(0, 5).toString() === '%PDF-', answer);
    const code = await c.stop();
    check('the server ends with 0', code === 0, code);
  }

  // ---- 6. the file names of Windows, and line ends of two characters -----------------------------
  run = spawnSync(process.execPath, [join(root, 'tests', 'lsp', 'names.mjs'), join(bin, 'dssslls' + exe), join(root, 'tests', 'lsp', 'data'), join(scratch, 'names'), join(bin, 'dazzle' + exe), join(prefix, 'xml.dcl')],
    { env: environment(bin), encoding: 'utf8' });
  check('the language server with the file names of Windows', run.status === 0, (run.stdout || '') + (run.stderr || ''));
  if (run.status === 0) console.log(run.stdout.trim());
  // ---- 7. the script's help, and a second installation ---------------------------------------
  // as a file, and as the one line of the README runs it: through a pipe,
  // where there is no file to read a help from
  run = installer(windows ? '-Help' : '--help');
  check('the script says its options', run.status === 0 && run.stdout.includes(windows ? '-Uninstall' : '--uninstall') && run.stdout.includes(windows ? '-Prefix' : '--prefix'), [run.status, run.stdout, run.stderr]);
  run = windows
    ? spawnSync('powershell.exe', ['-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass', '-Command', `Get-Content -Raw '${join(root, 'install.ps1').replace(/'/g, "''")}' | Invoke-Expression`], { env: { ...environment(), DAZZLE_HELP: '1' }, encoding: 'utf8' })
    : spawnSync('sh', ['-s', '--', '--help'], { env: environment(), input: readFileSync(join(root, 'install.sh')), encoding: 'utf8' });
  check('... through a pipe too, and installs nothing then', run.status === 0 && run.stdout.includes(windows ? '-Uninstall' : '--uninstall') && !run.stdout.includes('dazzle-install:'), [run.status, run.stdout, run.stderr]);
  // a second one at another place, taken away again: the first keeps the
  // catalog the engine laid out for itself
  const other = join(scratch, 'other place');
  run = installer(windows ? '-From' : '--from', resolve(from), windows ? '-Prefix' : '--prefix', other, ...(windows ? ['-NoPath'] : []));
  check('a second installation goes where it is told to', run.status === 0 && existsSync(join(other, 'bin', 'dazzle' + exe)), [run.status, run.stdout, run.stderr]);
  check('the engine has laid out its catalog under the home directory', existsSync(join(home, '.cache', 'dazzle')), existsSync(join(home, '.cache')) && readdirSync(join(home, '.cache')));
  run = installer(windows ? '-Uninstall' : '--uninstall', windows ? '-Prefix' : '--prefix', other);
  check('... and is taken away without the first one\'s catalog or programs', run.status === 0 && !existsSync(other) && existsSync(join(home, '.cache', 'dazzle')) && existsSync(join(bin, 'dazzle' + exe)), [run.status, run.stdout, run.stderr]);
  if (windows) check('... and the user\'s PATH still names the first', user_path().includes(bin), user_path());
  // a Mac with an Intel processor, and a shell that runs translated on Apple
  // silicon: a uname and a sysctl that answer as they do there. Nothing is
  // fetched: a directory without an archive says which one was looked for
  if (!windows) {
    const empty = mkdtempSync(join(scratch, 'empty-'));
    const nowhere = join(scratch, 'nowhere');
    const on = (name, arm64, ...options) => {
      const stand_in = join(scratch, name);
      mkdirSync(stand_in, { recursive: true });
      writeFileSync(join(stand_in, 'uname'), '#!/bin/sh\ncase "${1:-}" in -m) echo x86_64 ;; *) echo Darwin ;; esac\n', { mode: 0o755 });
      writeFileSync(join(stand_in, 'sysctl'), `#!/bin/sh\necho ${arm64}\n`, { mode: 0o755 });
      const r = spawnSync('sh', [join(root, 'install.sh'), '--prefix', nowhere, ...options], { env: environment(stand_in), encoding: 'utf8' });
      return { status: r.status, said: (r.stdout || '') + (r.stderr || ''), made: existsSync(nowhere) };
    };
    let r = on('intel', 0);
    check('on a Mac with an Intel processor the script names the last release for it, and makes nothing', r.status === 1 && /last release that has them is (\S+);[^]*install\.sh \| sh -s -- --version \1$/m.test(r.said) && !r.made, r);
    r = on('intel', 0, '--version', '2026-01-31-0123abc', '--from', empty);
    check('... and looks for the one that is named', r.status === 1 && r.said.includes('no dazzle-2026-01-31-0123abc-darwin-x86_64.tar.gz in ') && !r.made, r);
    r = on('intel', 0, '--from', empty);
    check('... or for one in the directory it is handed', r.status === 1 && r.said.includes('no archive for darwin-x86_64 lies in ') && !r.made, r);
    r = on('translated', 1, '--from', empty);
    check('a shell that runs translated on Apple silicon gets the programs for Apple silicon', r.status === 1 && r.said.includes('no archive for darwin-arm64 lies in ') && !r.made, r);
  }
} finally {
  // ---- 8. and away again ---------------------------------------------------------------------------
  run = installer(windows ? '-Uninstall' : '--uninstall');
  const removed = (run.stdout || '') + (run.stderr || '');
  check('the script takes it all away again', run.status === 0 && !existsSync(prefix) && !existsSync(join(home, '.cache', 'dazzle')), [removed, existsSync(prefix) && readdirSync(prefix)]);
  if (windows) check('... and the directory out of the user\'s PATH', !user_path().includes(bin), user_path());
}
ended();
console.log(`release-proof: PASS (${checks} checks on ${process.platform}-${process.arch}: the installation script and the archive alone -- the programs under a home directory, the engine's version, the commands of the book's first chapter with what the book shows, the parser, what the language server knows, the server as an editor starts it with the engine run from it, and all of it taken away again${windows ? '; line ends of two characters and the program\'s own name taken out of what was compared' : ''})`);
