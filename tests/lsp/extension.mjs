// The entry of the extension for Visual Studio Code, without the editor:
// which program it starts as the language server and which it names as the
// engine -- the ones a package made for a system brings along in bin/
// (tools/release-vsix.sh), those of the PATH where it brings none, and
// whatever the settings name instead.
//
//   node extension.mjs <editors/vscode> <scratch directory>
//
// The editor and the client library are stood in for: the entry is some
// forty lines, and what it hands to the client is all there is to hold.
// tests/lsp/vscode.sh runs the extension in a real editor.

import { createRequire } from 'node:module';
import { mkdirSync, cpSync, writeFileSync, rmSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';

const [extension, scratch_given] = process.argv.slice(2);
const scratch = resolve(scratch_given);
rmSync(scratch, { recursive: true, force: true });
mkdirSync(scratch, { recursive: true });
cpSync(join(extension, 'extension.js'), join(scratch, 'extension.js'));
const exe = process.platform === 'win32' ? '.exe' : '';

let checks = 0;
const failed = [];
function check(name, ok, detail) {
  checks++;
  if (!ok) failed.push(name + (detail !== undefined ? ': ' + JSON.stringify(detail) : ''));
}

// one activation with the settings given: what the client was made with,
// and what it is told when a setting changes
const require = createRequire(import.meta.url);
const Module = require('node:module');
const load = Module._load;
function activated(configured) {
  const made = { sent: [] };
  const listeners = [];
  const vscode = {
    workspace: {
      getConfiguration: () => ({ get: key => key in configured ? configured[key] : { server: 'dssslls', engine: 'dazzle', document: '', declaration: '', stylesheet: '', catalogs: [], checkOnSave: true }[key] }),
      onDidChangeConfiguration: listener => { listeners.push(listener); return { dispose() {} }; },
    },
    commands: { registerCommand: () => ({ dispose() {} }) },
    window: { activeTextEditor: undefined },
  };
  class LanguageClient {
    constructor(id, name, server, options) { Object.assign(made, { id, server, options }); }
    start() { made.started = true; return Promise.resolve(); }
    isRunning() { return true; }
    sendNotification(method, params) { made.sent.push([method, params]); }
    restart() {}
    stop() {}
  }
  Module._load = (request, ...rest) => request === 'vscode' ? vscode : request === 'vscode-languageclient/node' ? { LanguageClient } : load(request, ...rest);
  try {
    delete require.cache[require.resolve(join(scratch, 'extension.js'))];
    const entry = require(join(scratch, 'extension.js'));
    entry.activate({ extensionPath: scratch, subscriptions: [] });
  } finally {
    Module._load = load;
  }
  made.changed = affected => { for (const l of listeners) l({ affectsConfiguration: section => section === affected }); };
  return made;
}

// a package without a program: those of the PATH
let made = activated({});
check('without a program of its own the extension starts the dssslls of the PATH', made.started && made.server.command === 'dssslls', made.server);
check('... and names the dazzle of the PATH as the engine', made.options.initializationOptions.engine === 'dazzle', made.options.initializationOptions);
check('the server is told the other settings as they are', made.options.initializationOptions.checkOnSave === true && made.options.initializationOptions.document === '', made.options.initializationOptions);

// a package for a system: the programs in bin/
mkdirSync(join(scratch, 'bin'));
writeFileSync(join(scratch, 'bin', 'dssslls' + exe), '', { mode: 0o644 });
writeFileSync(join(scratch, 'bin', 'dazzle' + exe), '', { mode: 0o644 });
made = activated({});
check('with a program in bin/ that one is the server', made.server.command === join(scratch, 'bin', 'dssslls' + exe), made.server);
check('... and the engine beside it the engine', made.options.initializationOptions.engine === join(scratch, 'bin', 'dazzle' + exe), made.options.initializationOptions);
if (!exe) check('a program unpacked without its mark is made one', (statSync(join(scratch, 'bin', 'dssslls')).mode & 0o111) === 0o111 && (statSync(join(scratch, 'bin', 'dazzle')).mode & 0o111) === 0o111);
made.changed('editor');
check('a setting of another section changed: nothing is told', made.sent.length === 0, made.sent);
made.changed('dsssl');
check('a setting of this one changed: the server is told them all, with the engine that came along',
  made.sent.length === 1 && made.sent[0][0] === 'workspace/didChangeConfiguration' && made.sent[0][1].settings.dsssl.engine === join(scratch, 'bin', 'dazzle' + exe), made.sent);

// the settings name other programs
made = activated({ server: '/opt/other/dssslls', engine: 'dazzle-next' });
check('a server named in the settings is the one started, whatever lies in bin/', made.server.command === '/opt/other/dssslls', made.server);
check('... and an engine named there the engine', made.options.initializationOptions.engine === 'dazzle-next', made.options.initializationOptions);

if (failed.length) {
  console.log(`dssslls-extension: FAIL (${failed.length} of ${checks} checks)`);
  for (const f of failed) console.log('  ' + f.slice(0, 800));
  process.exit(1);
}
console.log(`dssslls-extension: PASS (${checks} checks: the programs a package brings along are the ones started, those of the PATH where it brings none, and those the settings name before either)`);
