// A client for a language server, as an editor is one: it starts the server,
// frames messages over its standard input and output, and keeps what the
// server says without being asked (the problems of each file).

import { spawn } from 'node:child_process';
import { pathToFileURL } from 'node:url';

export const uri = path => pathToFileURL(path).href;

export class Client {
  constructor(program, args = []) {
    this.server = spawn(program, args, { stdio: ['pipe', 'pipe', 'inherit'] });
    this.buffer = Buffer.alloc(0);
    this.waiting = new Map();
    this.next = 1;
    this.problems = new Map();
    this.published = new Map();
    this.messages = [];
    this.heard = [];
    this.asked = [];
    this.exited = new Promise(resolve => this.server.on('exit', resolve));
    this.server.stdout.on('data', chunk => {
      this.buffer = Buffer.concat([this.buffer, chunk]);
      for (;;) {
        const head = this.buffer.indexOf('\r\n\r\n');
        if (head < 0) return;
        const length = Number(/Content-Length: (\d+)/i.exec(this.buffer.subarray(0, head).toString())[1]);
        if (this.buffer.length < head + 4 + length) return;
        const message = JSON.parse(this.buffer.subarray(head + 4, head + 4 + length).toString());
        this.buffer = this.buffer.subarray(head + 4 + length);
        this.take(message);
      }
    });
  }

  take(message) {
    if (message.id !== undefined && this.waiting.has(message.id)) {
      const { resolve, reject } = this.waiting.get(message.id);
      this.waiting.delete(message.id);
      if (message.error) reject(Object.assign(new Error(message.error.message), { code: message.error.code }));
      else resolve(message.result);
      return;
    }
    // what the server asks of the editor is granted
    if (message.id !== undefined && message.method) {
      this.asked.push(message);
      this.send({ id: message.id, result: null });
      return;
    }
    if (message.method === 'textDocument/publishDiagnostics') {
      this.problems.set(message.params.uri, message.params.diagnostics);
      this.published.set(message.params.uri, (this.published.get(message.params.uri) || 0) + 1);
    } else if (message.method === 'window/showMessage') this.messages.push(message.params.message);
    for (const one of this.heard.splice(0)) one(message);
  }

  send(message) {
    const body = Buffer.from(JSON.stringify({ jsonrpc: '2.0', ...message }));
    this.server.stdin.write(`Content-Length: ${body.length}\r\n\r\n`);
    this.server.stdin.write(body);
  }

  request(method, params) {
    const id = this.next++;
    return new Promise((resolve, reject) => {
      this.waiting.set(id, { resolve, reject });
      this.send({ id, method, params });
    });
  }

  notify(method, params) { this.send({ method, params }); }

  // what the server said of a file after everything sent so far was read:
  // a request is answered in its turn, so its answer is behind them
  async problemsOf(path) {
    await this.request('workspace/symbol', { query: '\u0000' });
    return this.problems.get(uri(path)) || [];
  }

  async start(folder, options = {}) {
    const capabilities = { workspace: { didChangeWatchedFiles: { dynamicRegistration: true } } };
    const result = await this.request('initialize', { processId: process.pid, rootUri: folder ? uri(folder) : null, capabilities, initializationOptions: options });
    this.notify('initialized', {});
    return result;
  }

  open(path, text, version = 1) {
    this.notify('textDocument/didOpen', { textDocument: { uri: uri(path), languageId: 'dsssl', version, text } });
  }

  // the whole text replaced, or a part of it: [startLine, startCharacter, endLine, endCharacter, text]
  change(path, version, ...changes) {
    this.notify('textDocument/didChange', {
      textDocument: { uri: uri(path), version },
      contentChanges: changes.map(c => typeof c === 'string' ? { text: c }
        : { range: { start: { line: c[0], character: c[1] }, end: { line: c[2], character: c[3] } }, text: c[4] }),
    });
  }

  at(path, line, character, more = {}) {
    return { textDocument: { uri: uri(path) }, position: { line, character }, ...more };
  }

  async stop() {
    await this.request('shutdown', null);
    this.notify('exit', null);
    this.server.stdin.end();
    return this.exited;
  }
}

// the place of a text in a text: [line, character] of its first character,
// plus `into` characters; the n-th occurrence (from 0)
export function place(text, what, into = 0, nth = 0) {
  let at = -1;
  for (let i = 0; i <= nth; i++) {
    at = text.indexOf(what, at + 1);
    if (at < 0) throw new Error(`"${what}" is not in the text ${nth + 1} times`);
  }
  at += into;
  const before = text.slice(0, at);
  const line = before.split('\n').length - 1;
  return [line, at - (before.lastIndexOf('\n') + 1)];
}

// a text with edits applied, as an editor applies them
export function applied(text, edits) {
  const lines = text.split('\n');
  const offset = p => lines.slice(0, p.line).reduce((n, l) => n + l.length + 1, 0) + p.character;
  const sorted = [...edits].sort((a, b) => offset(b.range.start) - offset(a.range.start));
  for (const e of sorted) text = text.slice(0, offset(e.range.start)) + e.newText + text.slice(offset(e.range.end));
  return text;
}
