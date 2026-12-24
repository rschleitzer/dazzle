// The language server as a page keeps it: one message at a time.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const web = process.env.DAZZLE_WEB;
const { MemoryFiles } = await import(pathToFileURL(join(web, 'wasi.mjs')));
const { Server } = await import(pathToFileURL(join(web, 'dssslls.mjs')));
const module = await WebAssembly.compile(readFileSync(join(web, 'dssslls.wasm')));

let text = readFileSync('draft.dsl', 'utf8');
const files = new MemoryFiles({ '/work/draft.dsl': text });
files.dirs.add('/home');
const server = new Server(module, { files, cwd: '/work', env: { HOME: '/home' } });
const uri = 'file:///work/draft.dsl';

// What the server says without being asked: the problems of a file.
server.said = message => {
  if (message.method !== 'textDocument/publishDiagnostics') return;
  console.log('problems:', message.params.diagnostics.length);
  for (const problem of message.params.diagnostics)
    console.log(`  line ${problem.range.start.line + 1}: ${problem.message}`);
};

// 1. Begun for a folder, and a text opened: the page holds it, not a disk.
const begun = await server.start('file:///work');
console.log('commands it names:', (begun.capabilities.executeCommandProvider?.commands ?? []).length);
await server.open(uri, text);

// 2. A question: what may stand behind "(make par"?
const line = text.split('\n').findIndex(l => l.includes('(make paragraf'));
const asked = await server.request('textDocument/completion', {
  textDocument: { uri },
  position: { line, character: '  (make par'.length },
});
console.log('completions:', asked.items.map(item => item.label).join(', '));

// 3. The text changes: the page says so, and the server judges it again.
text = text.replace('paragraf', 'paragraph');
await server.change(uri, text, 2);

// 4. The places of the rules for an element, a question of this server's own.
const rules = await server.request('dsssl/rules', { textDocument: { uri }, name: 'p' });
console.log('rules for p: line', rules.map(place => place.range.start.line + 1).join(', '));

// 5. What a process does, a page's server refuses.
try {
  await server.request('workspace/executeCommand', { command: 'dsssl.check', arguments: [] });
} catch (refusal) {
  console.log('dsssl.check:', refusal.message);
}
