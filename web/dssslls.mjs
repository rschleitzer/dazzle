// web/dssslls.mjs -- the language server for DSSSL kept by a page.
//
// The program dssslls waits at its standard input for the next message of
// the Language Server Protocol; a page cannot let a module wait. Built as a
// library (web/dssslls.scaly, `web/build.sh dssslls`) the module is
// instantiated once and handed one message at a time; what the server says
// to a message -- its answer, and whatever it says without being asked --
// it writes framed as it does for an editor, and is read here when the call
// returns. The messages are the protocol's own: what an editor sends over
// the standard input is what a page hands to `tell`.
//
//   import { MemoryFiles } from './wasi.mjs';
//   import { Server } from './dssslls.mjs';
//   const files = new MemoryFiles({ '/work/main.dsl': text, '/work/doc.dtd': dtd });
//   const server = new Server(await WebAssembly.compileStreaming(fetch('dssslls.wasm')), { files });
//   server.said = message => { ... };          // what it says without being asked
//   await server.start('file:///work', { document: 'doc.xml', lexical: true });
//   server.open('file:///work/main.dsl', text);
//   const hover = await server.request('textDocument/hover', { textDocument: { uri }, position });
//
// The files of a specification -- what an entity names, an external
// specification, a catalog, the document type of the configured document --
// the server reads from `files`, the file system of the module: a page
// gives it the files it gives its engine, and tells the server of a file
// that changed there as an editor tells of one on the disk
// (workspace/didChangeWatchedFiles).
//
// What a server kept so does NOT do: start the engine. `dsssl.check`,
// `dsssl.buildPdf` and `dsssl.buildFot` are not among the commands it names
// (it names none): the page has an engine and sets the document itself.
//
// A call that ends the module -- a trap -- leaves nothing of the server.
// The next message gets a new instance, which is told first what this one
// was told: how it was started, its settings, and every text that is open
// with the version it has -- kept here from the messages themselves, so
// whoever tells them (`tell`, or the conveniences under it).
import { MemoryFiles } from './wasi.mjs';
import { Library } from './library.mjs';

const encoder = new TextEncoder();
const decoder = new TextDecoder();

// the messages in what the server wrote: each behind its header
export function framed(bytes) {
  const messages = [];
  let at = 0;
  for (;;) {
    let head = -1;
    for (let i = at; i + 3 < bytes.length; i++)
      if (bytes[i] === 13 && bytes[i + 1] === 10 && bytes[i + 2] === 13 && bytes[i + 3] === 10) { head = i; break; }
    if (head < 0) break;
    const length = Number(/Content-Length: *(\d+)/i.exec(decoder.decode(bytes.subarray(at, head)))?.[1] ?? -1);
    if (length < 0 || head + 4 + length > bytes.length) break;
    messages.push(JSON.parse(decoder.decode(bytes.subarray(head + 4, head + 4 + length))));
    at = head + 4 + length;
  }
  return messages;
}

// a text with the changes of a textDocument/didChange applied: each the
// whole text, or the part between two places (a line, and a character in it
// counted in UTF-16 code units, as a string of JavaScript counts)
function changed(text, changes) {
  for (const c of changes) {
    if (!c.range) { text = c.text; continue; }
    const at = p => {
      let from = 0;
      for (let line = 0; line < p.line; line++) {
        const end = text.indexOf('\n', from);
        if (end < 0) return text.length;
        from = end + 1;
      }
      const end = text.indexOf('\n', from);
      return Math.min(from + p.character, end < 0 ? text.length : end);
    };
    const from = at(c.range.start), to = at(c.range.end);
    text = text.slice(0, from) + c.text + text.slice(to);
  }
  return text;
}

export class Server {
  constructor(module, { files = new MemoryFiles(), cwd = '/', env = {} } = {}) {
    this.library = new Library(module, { name: 'dssslls', env, cwd, files });
    this.files = files;
    this.next = 1;
    // what a new instance is told first
    this.begun = null;
    this.settings = null;
    this.texts = new Map();       // uri -> { text, version }
    // what the server says without being asked: (message) => void
    this.said = null;
    // the problems it last said of each file, by uri
    this.problems = new Map();
    // how many instances there were
    this.lost = 0;
    this.turn = Promise.resolve();
  }

  // One message of the protocol, an object: answers what the server said
  // to it, each an object, in the order it said them. One after the other.
  tell(message) {
    const run = this.turn.then(() => this.#tell(message));
    this.turn = run.catch(() => {});
    return run;
  }

  async #tell(message, again = false) {
    const lib = this.library;
    const fresh = !lib.instance;
    await lib.ready();
    if (fresh && !again && this.begun) await this.#told_again();
    const wasi = lib.wasi;
    const body = encoder.encode(JSON.stringify({ jsonrpc: '2.0', ...message }));
    const at = lib.put(body);
    const result = await lib.call('dssslls_message', at.at, at.length);
    const messages = framed(wasi.stdout_bytes());
    if (!again) this.#keep(message);
    if (result.status !== 0) {
      this.lost++;
      throw Object.assign(new Error(`the server stopped (${result.status}) ${result.stderr}`.trim()), { messages });
    }
    for (const m of messages) {
      if (m.method === 'textDocument/publishDiagnostics') this.problems.set(m.params.uri, m.params.diagnostics);
      if (m.id === undefined || m.method !== undefined) this.said?.(m);
    }
    return messages;
  }

  // what a new instance would have to be told: read from the messages
  // themselves, whoever sends them
  #keep(message) {
    const p = message.params;
    switch (message.method) {
      case 'initialize': this.begun = p; break;
      case 'workspace/didChangeConfiguration': this.settings = p.settings; break;
      case 'textDocument/didOpen': this.texts.set(p.textDocument.uri, { text: p.textDocument.text, version: p.textDocument.version }); break;
      case 'textDocument/didChange': {
        const had = this.texts.get(p.textDocument.uri);
        if (had) this.texts.set(p.textDocument.uri, { text: changed(had.text, p.contentChanges), version: p.textDocument.version });
        break;
      }
      case 'textDocument/didClose': this.texts.delete(p.textDocument.uri); this.problems.delete(p.textDocument.uri); break;
      default:
    }
  }

  // a new instance told what the one before it was told
  async #told_again() {
    await this.#tell({ id: 0, method: 'initialize', params: this.begun }, true);
    await this.#tell({ method: 'initialized', params: {} }, true);
    if (this.settings) await this.#tell({ method: 'workspace/didChangeConfiguration', params: { settings: this.settings } }, true);
    for (const [uri, { text, version }] of this.texts)
      await this.#tell({ method: 'textDocument/didOpen', params: { textDocument: { uri, languageId: 'dsssl', version, text } } }, true);
  }

  // a request: its result, or an error with the server's message
  async request(method, params) {
    const id = this.next++;
    const messages = await this.tell({ id, method, params });
    const answer = messages.find(m => m.id === id && m.method === undefined);
    if (!answer) throw new Error(`the server did not answer ${method}`);
    if (answer.error) throw Object.assign(new Error(answer.error.message), { code: answer.error.code });
    return answer.result;
  }

  notify(method, params) { return this.tell({ method, params }); }

  // the server started for a folder (a file: URI, or null): what it can do
  async start(folder = null, options = {}, capabilities = {}) {
    const result = await this.request('initialize', { processId: null, rootUri: folder, capabilities, initializationOptions: options });
    await this.notify('initialized', {});
    return result;
  }

  // its settings, as an editor says them when they change
  configure(settings) {
    return this.notify('workspace/didChangeConfiguration', { settings: { dsssl: { ...(this.settings?.dsssl ?? {}), ...settings } } });
  }

  // a text the page holds: opened, changed (whole, or the parts of it that
  // are other: { range, text } as the protocol has them), closed
  open(uri, text, version = 1) {
    return this.notify('textDocument/didOpen', { textDocument: { uri, languageId: 'dsssl', version, text } });
  }
  change(uri, text, version, changes = null) {
    return this.notify('textDocument/didChange', { textDocument: { uri, version }, contentChanges: changes ?? [{ text }] });
  }
  close(uri) {
    return this.notify('textDocument/didClose', { textDocument: { uri } });
  }

  // files of the module's file system that came, changed or went, by uri
  files_changed(uris) {
    return this.notify('workspace/didChangeWatchedFiles', { changes: uris.map(uri => ({ uri, type: 2 })) });
  }
}
