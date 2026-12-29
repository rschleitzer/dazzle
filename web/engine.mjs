// The engine, kept by a page and run again and again in ONE instance.
//
// wasi.mjs runs a program once: an instance, its start, its end. A page that
// sets a document again at every change would have a new instance made for
// every one of them, and with it everything the program builds before it
// gets to its work. Here the engine is a library (web/engine.scaly, built by
// web/build.sh as engine.wasm): the standard library's library.mjs keeps its
// instance, and every run is a call of its routine `dazzle_run` with the
// arguments the program dazzle takes. What a run allocated it has given
// back when the call returns, so the memory a thousand runs take is the
// memory the largest of them took.
//
//   const engine = new Engine(module, { env, cwd: '/work', files });
//   const { status, stdout, stderr } = await engine.run(['-t', 'canvas', '-d', 'a.dsl', 'a.xml']);
//   files.read('/work/a.json')        // what the run wrote
//   files.write('/work/a.xml', next)  // the next document
//   await engine.run([...])           // the same instance
//
// The files are a MemoryFiles of wasi.mjs and stay with the engine: a run
// reads what is in them then.
//
// What does NOT carry over is on purpose:
//  - the environment and the working directory are read when the instance is
//    made (the C library reads them once), so they are the constructor's;
//  - a run that ends the program -- `exit`, a trap, a Scaly panic -- leaves
//    the instance where it stopped, its stack not unwound. That instance is
//    dropped, and the next run gets a new one: `status` is the exit code, or
//    the string `trap: ...`;
//  - a memory grows and never shrinks. With `recycle_above` (bytes) an
//    instance whose memory has grown past that is dropped after its run, so
//    one large document does not stay with the page for good.
import { MemoryFiles } from './wasi.mjs';
import { Library } from './library.mjs';

export class Engine {
  constructor(module, { env = {}, cwd = '/', files = new MemoryFiles(), recycle_above = 0 } = {}) {
    this.files = files;
    this.library = new Library(module, { name: 'dazzle', env, cwd, files, recycle_above });
  }

  // how many instances there were
  get instances() {
    return this.library.instances;
  }

  // the bytes of the engine's memory in use, 0 without an instance
  memory_bytes() {
    return this.library.memory_bytes();
  }

  // drop the instance; the next run makes a new one
  drop() {
    this.library.drop();
  }

  // One run: `args` as the program dazzle takes them, without its name.
  // Answers { status, stdout, stderr } -- what the program would have ended
  // with, and the texts of this run alone.
  async run(args = []) {
    for (const a of args)
      if (String(a).includes('\0')) throw new Error('an argument holds a 0 character');
    await this.library.ready();
    // the arguments one behind the other, each ended by a 0
    const laid = this.library.put(args.map(a => a + '\0').join(''));
    const { value, status, stdout, stderr } = await this.library.call('dazzle_run', laid.at, args.length);
    return { status: status === 0 ? value : status, stdout, stderr };
  }
}

// A document set again and again, as it is edited: what need not be done
// for every key is kept (web/engine.scaly says how).
//
//   const session = new Session(module, { env, cwd: '/work', files });
//   let { status, stderr, head, count, changed } =
//     await session.set(['-t', 'canvas', '--origins', '--apart', '-o', 'a.json', '-d', 'a.dsl', 'a.xml']);
//   // head: what the pages share (JSON, a text); count: how many pages
//   // there are; changed: [[page, bytes], ...] -- the pages that are other
//   // than the session said them last (all of them the first time), each
//   // the JSON of its line of the description
//   files.write('/work/a.xml', next);
//   ({ changed } = await session.set([...]));     // the stylesheet is not read again
//   // a key: the own characters of an element between two of its child
//   // elements (or one and an end of it) are another text
//   const typed = await session.type(element, from, count, text);
//   // typed.status 0: the pages set again from what is kept, `changed` as
//   // above; 'whole': not to be had that way -- set() it is
//   await session.run(['-t', 'pdf', '-o', 'a.pdf', '-d', 'a.dsl', 'a.xml']);   // as Engine.run, in the same instance
//
// THE STYLESHEET IS READ ONCE. The first set() runs the engine until the
// stylesheet is loaded and keeps the bytes of its memory as they are then;
// every later one with the same arguments but the document puts them back
// and goes on from there. Putting the memory back is what makes that sound:
// an interpreter that has styled a document is left with what it worked
// out for it, and is not asked to forget.
//  - The bytes kept end where the runs to come allocate (`reserve` bytes
//    are taken and given back first, so that is behind everything in use).
//    A run that needs more makes the memory grow behind what the bytes
//    know of; the next set() then begins anew, with a new instance and as
//    much reserved as a SETTING needed -- what the memory was when set()
//    returned, not what it is now: every change() since has left what it
//    read behind that (see there), and reserving for that as well made
//    each new instance larger than the one before until there was no
//    memory to give it.
//  - What the changes leave has ROOM of its own, reserved with what a
//    setting takes (`room` bytes, half a gigabyte unless the constructor
//    is told another; less where the memory cannot be had): as long as
//    they stay in it the memory does not grow, and the next set() gives
//    all of it back by putting the bytes back -- no new instance, the
//    stylesheet not read again. Reserved is not used: the pages of a
//    memory nothing was written to are not there. Where the room is used
//    up, change() makes that setting itself and answers as for a change.
//  - type() is for the time between a key and the next set(): it is what
//    the pages are if the stylesheet makes of the new text what it made of
//    the old. set() says what they are.
// The arguments name the page description (-o) and ask for its pages apart
// (--apart); what is in `files` under that name is the engine's.
const decoder = new TextDecoder(), encoder = new TextEncoder();

// two byte arrays that begin where their buffers do
// A page of the description, read (JSON.parse of its line), as it is
// behind a change the engine did not say it for: where `now` elements
// stand from the element `at` on in place of `was`, an element of the
// index `at + was` or more has `now - was` more -- in the marks, in the
// lines (the element of the paragraph, and of one made in a mode), in the
// runs, and in a link that names its destination by its element
// ("#e:" and the index), and in the parts of footnotes at its foot and
// where they are called (the element each was made under). One of those that went is no element (-1): a
// page that shows one is said by the engine, so only a link can name it.
export function shift_page(page, { at, was, now }) {
  const from = at + was, by = now - was;
  const moved = e => e >= from ? e + by : e >= at ? -1 : e;
  for (const mark of page.marks ?? []) mark[0] = moved(mark[0]);
  for (const note of page.notes ?? []) note[0] = moved(note[0]);
  for (const call of page.calls ?? []) call[0] = moved(call[0]);
  for (const line of page.lines ?? []) {
    line[6] = moved(line[6]);
    if (line.length > 8) line[8] = moved(line[8]);
    for (const run of line[5]) run[5] = moved(run[5]);
  }
  for (const op of page.ops ?? []) {
    if (op[0] !== 'link') continue;
    const name = op[op.length - 1];
    if (typeof name === 'string' && /^#e:\d+$/.test(name)) op[op.length - 1] = '#e:' + moved(Number(name.slice(3)));
  }
  return page;
}

// ... and the same of a page as its line of the description, a text: the
// operations are not read for it -- they are most of the line, and of
// them only a link names an element. (`,"lines":[` and `["link",` are in
// no string of the line: a quote in a string is written with a backslash.)
function shift_line(text, moves) {
  const cut = text.lastIndexOf(',"lines":[');
  if (cut < 0) {
    const page = JSON.parse(text);
    for (const move of moves) shift_page(page, move);
    return JSON.stringify(page);
  }
  const rest = JSON.parse('{' + text.slice(cut + 1));
  for (const move of moves) shift_page(rest, move);
  let ops = text.slice(0, cut);
  if (ops.includes('"#e:')) ops = ops.replace(/(\["link",[^\]"]*"#e:)(\d+)("\])/g, (all, before, number, behind) => {
    let e = Number(number);
    for (const { at, was, now } of moves) if (e >= 0) e = e >= at + was ? e + now - was : e >= at ? -1 : e;
    return before + e + behind;
  });
  return ops + ',' + JSON.stringify(rest).slice(1);
}

function same(a, b) {
  if (a.length !== b.length) return false;
  const words = a.length >> 2;
  const x = new Uint32Array(a.buffer, a.byteOffset, words), y = new Uint32Array(b.buffer, b.byteOffset, words);
  for (let i = 0; i < words; i++) if (x[i] !== y[i]) return false;
  for (let i = words << 2; i < a.length; i++) if (a[i] !== b[i]) return false;
  return true;
}

export class Session {
  constructor(module, { env = {}, cwd = '/', files = new MemoryFiles(), reserve = 64 << 20, room = 512 << 20 } = {}) {
    this.files = files;
    this.cwd = cwd;
    this.library = new Library(module, { name: 'dazzle', env, cwd, files });
    this.reserve = reserve;
    // how much the changes between two settings may leave behind, and how
    // much of that was reserved for them (`roomy`)
    this.room = room;
    this.roomy = 0;
    // where what is reserved begins; where the memory in use ended after
    // the last setting and where it ends now, as the allocator says it;
    // the most one change added
    this.end = 0;
    this.set_top = 0;
    this.top = 0;
    this.step = 0;
    // the arguments the stylesheet was loaded for, the memory as it was
    // then and how large; whether a run has been since
    this.key = null;
    this.bytes = null;
    this.size = 0;
    this.run_since = false;
    // the memory when the last set() returned: what a setting takes
    this.set_size = 0;
    // how often the stylesheet was read, and how often the document was
    // set whole in the place of a change, to give the memory back
    this.prepared = 0;
    this.anew = 0;
    // the pages as they were said last (`pages`), and what they share; of
    // a page not said since elements came or went before its own, the
    // changes its indexes are still to be moved by
    this.held = [];
    this.moves = [];
    this.head = '';
    this.output = null;
    this.typable = false;
  }

  memory_bytes() {
    return this.library.memory_bytes();
  }

  // The bytes the changes since the last set() left in the memory, which
  // that set() gives back; where they are more than they may be, change()
  // sets the document whole itself (`whole` of its answer). A host that
  // would rather set when it has the time than at the change that finds
  // the room used up asks here.
  left_behind() {
    return this.library.instance && this.bytes ? Math.max(0, this.top - this.set_top) : 0;
  }

  // where the memory in use ends: where the allocator would lay a megabyte
  // more (0: it cannot be asked). A megabyte free below that is not seen,
  // so this may say less than is in use -- never more.
  async #top() {
    const asked = await this.library.call('dazzle_reserve', 1 << 20);
    return asked.status === 0 ? asked.value >>> 0 : 0;
  }

  // forget the pages said: the next set() says all of them
  forget() {
    this.held = [];
    this.moves = [];
    this.head = '';
  }

  // the page of a number as it is now, its bytes (see `shift_page`)
  page(number) {
    const moves = this.moves[number];
    if (moves && this.held[number]) this.held[number] = encoder.encode(shift_line(decoder.decode(this.held[number]), moves));
    this.moves[number] = undefined;
    return this.held[number];
  }

  // the pages as they were said last, each as it is now
  get pages() {
    for (let i = 0; i < this.held.length; i++) this.page(i);
    return this.held;
  }

  // the stylesheet is another (a file of it was written): the next set()
  // reads it
  renew() {
    this.bytes = null;
    this.typable = false;
  }

  #lay(args) {
    return this.library.put(args.map(a => a + '\0').join(''));
  }

  // the page description the engine wrote: what it shares, and the pages
  // that are other than those held -- or, with `all`, every page it wrote
  #read(all = false) {
    const file = this.files.read(this.output);
    if (!file) return null;
    let end = file.indexOf(10);
    if (end < 0) return null;
    const head = decoder.decode(file.subarray(0, end));
    const count = Number((/"pages":(\d+)\}$/.exec(head) ?? [])[1]);
    if (!Number.isInteger(count)) return null;
    const changed = [];
    let at = end + 1;
    while (at < file.length) {
      end = file.indexOf(10, at);
      if (end < 0) end = file.length;
      // {"page":N,
      let number = 0, i = at + 8;
      while (file[i] >= 48 && file[i] <= 57) number = number * 10 + file[i++] - 48;
      const line = file.slice(at, end);
      // (with `all` the page held is not looked at, nor moved for it)
      const held = all ? null : this.page(number);
      if (!held || !same(held, line)) {
        this.moves[number] = undefined;
        this.held[number] = line;
        changed.push([number, line]);
      }
      at = end + 1;
    }
    this.held.length = Math.min(this.held.length, count);
    this.moves.length = Math.min(this.moves.length, count);
    this.head = head;
    return { head, count, changed };
  }

  // A run of the program's kind in the session's instance (a PDF of the
  // document): what is kept stays, a key can be set after it.
  async run(args = []) {
    for (const a of args)
      if (String(a).includes('\0')) throw new Error('an argument holds a 0 character');
    await this.library.ready();
    const { value, status, stdout, stderr } = await this.library.call('dazzle_run', this.#lay(args).at, args.length);
    if (status !== 0) {
      this.bytes = null;
      this.typable = false;
    }
    return { status: status === 0 ? value : status, stdout, stderr };
  }

  // One run of the document: `args` as the program takes them, the
  // document last. { status, stdout, stderr, head, count, changed }.
  async set(args = []) {
    for (const a of args)
      if (String(a).includes('\0')) throw new Error('an argument holds a 0 character');
    const o = args.indexOf('-o');
    if (o < 0 || o + 2 > args.length || !args.includes('--apart')) throw new Error('a session is given -o and --apart');
    const output = args[o + 1].startsWith('/') ? args[o + 1] : this.cwd.replace(/\/$/, '') + '/' + args[o + 1];
    if (output !== this.output) this.forget();
    this.output = output;
    this.typable = false;
    const key = args.slice(0, -1).join('\0');
    let said = '';
    // (the memory grew: by the last setting, which then needs more reserved
    // -- or by the changes since, which need nothing but a new instance)
    const grown = this.bytes && this.library.instance && this.library.memory_bytes() > this.size;
    if (grown && this.set_size > this.size) this.reserve = Math.max(this.reserve, Math.ceil((this.set_size - this.bytes.length) * 1.25));
    // (or it did not grow, and the last setting kept more than was reserved
    // for one: it took that from the room of the changes)
    const cramped = this.bytes && this.library.instance && key === this.key && this.set_top - this.end > this.reserve;
    if (cramped) this.reserve = Math.max(this.reserve, Math.ceil((this.set_top - this.end) * 1.25));
    if (!this.bytes || key !== this.key || !this.library.instance || grown || cramped) {
      // the stylesheet is read, in an instance of its own
      this.bytes = null;
      this.library.drop();
      await this.library.ready();
      const loaded = await this.library.call('dazzle_prepare', this.#lay(args).at, args.length);
      if (loaded.status !== 0 || loaded.value !== 0) {
        this.library.drop();
        return { status: loaded.status !== 0 ? loaded.status : loaded.value, stdout: loaded.stdout, stderr: loaded.stderr, head: '', count: 0, changed: [] };
      }
      said = loaded.stderr;
      // (what a setting takes, and room for what the changes leave -- half
      // of it, a quarter, none, where the memory cannot be had; and where
      // not even what a setting takes can be had BEFORE it, half of that,
      // a quarter: the setting then makes the memory grow as far as it
      // needs, and the next one begins anew -- a page that has just the
      // memory for a setting sets, where asking for all of it in advance
      // ended in "no memory")
      let behind, reserve = this.reserve, roomy = Math.max(0, Math.min(this.room, 0x7fff0000 - reserve));
      for (;;) {
        behind = await this.library.call('dazzle_reserve', reserve + roomy);
        if (behind.status !== 0 || behind.value >>> 0 !== 0) break;
        if (roomy > 0) roomy = roomy > (32 << 20) ? roomy >>> 1 : 0;
        else if (reserve > (1 << 20)) reserve >>>= 1;
        else break;
      }
      this.roomy = roomy;
      const end = behind.status === 0 ? behind.value >>> 0 : 0;
      if (end === 0) {
        this.library.drop();
        return { status: `no memory (${behind.status}, ${behind.value})`, stdout: '', stderr: said + behind.stderr, head: '', count: 0, changed: [] };
      }
      const memory = this.library.instance.exports.memory;
      this.bytes = new Uint8Array(memory.buffer, 0, Math.min(end + 4096, memory.buffer.byteLength)).slice();
      this.size = memory.buffer.byteLength;
      this.end = end;
      this.set_size = 0;
      this.set_top = this.top = end;
      if (key !== this.key) this.step = 0;
      this.key = key;
      this.prepared++;
    } else if (this.run_since)
      new Uint8Array(this.library.instance.exports.memory.buffer).set(this.bytes);
    this.run_since = true;
    const run = await this.library.call('dazzle_set', this.#lay(args).at, args.length);
    if (run.status !== 0) {
      // (the instance is gone: exit, a trap)
      this.bytes = null;
      return { status: run.status, stdout: run.stdout, stderr: said + run.stderr, head: '', count: 0, changed: [] };
    }
    this.set_size = this.library.memory_bytes();
    this.set_top = this.top = await this.#top();
    const read = run.value === 0 ? this.#read() : null;
    if (!read) return { status: run.value !== 0 ? run.value : 'no page description', stdout: run.stdout, stderr: said + run.stderr, head: '', count: 0, changed: [] };
    this.typable = true;
    return { status: 0, stdout: run.stdout, stderr: said + run.stderr, laid: await this.#laid(), ...read };
  }

  // how many pages the layout set for the call before: all of them, twice
  // and more, where the document was laid out; those of one page sequence
  // where a key or a change was set there by itself
  async #laid() {
    const asked = await this.library.call('dazzle_laid');
    return asked.status === 0 ? asked.value : 0;
  }

  // The document as its file has it now, set whole, in the place of a
  // change that cannot be set with what is kept because the memory does
  // not hold it: the answer is that of a change -- the pages that are
  // other than those held, which are moved first where elements came or
  // went -- and `whole` of it is true.
  async #anew(args, shift) {
    if (shift) for (let i = 0; i < this.held.length; i++) if (this.held[i]) (this.moves[i] ??= []).push(shift);
    const set = await this.set(args);
    if (set.status !== 0) return set;
    this.anew++;
    return { ...set, resumed: false, declared: true, shift, whole: true };
  }

  // The document `set` set last, CHANGED (its file is written): what
  // changed is in the element `parent` (its index among the document's
  // elements, before and now) -- from the element `at` on, `now` elements
  // stand where `was` stood, and everything else is as it was. The engine
  // sets it with what it kept: only the elements the change is in, and
  // what changed, are processed. Answers as `set` does; { status: 'whole' }
  // where that cannot be done -- the document is to be `set` then.
  // Where elements came or went (`was` is not `now`), `changed` has every
  // page the engine wrote, and a page it did NOT say is the page it was
  // but for the indexes of the elements behind the change: `shift` of the
  // answer is { at, was, now } then (null otherwise) -- for `shift_page`,
  // by whoever holds pages read. `pages` here are moved when asked for.
  // The pages are those of a whole setting where an element that did not
  // change is made into what it was made into before; a number that counts
  // on behind what came in is not, and `set` says what it is. Every such
  // run leaves what it read in the memory -- the document, not its
  // document type: where the declaration is the one the run before read,
  // that run's is taken (`declared` of the answer is false then) --, and
  // a setting of the whole document gives it back. THE SESSION MAKES THAT
  // SETTING ITSELF, in the place of the change, and answers as for a
  // change (`whole` of the answer is true, `resumed` false; the pages said
  // are those that are other than the pages held, moved first where
  // elements came or went): where the changes since the last setting
  // have left more than `most` bytes (the session's `room` unless told
  // another, and never more than the room that could be reserved); where,
  // as long as that is no more than the room reserved, a change like the
  // largest so far would not fit into what is left of it -- the setting
  // then needs no new instance --; and where the run of the change ended
  // the instance, the memory not to be had (`failed` of the answer says
  // what it ended with). So a hand that does not rest is answered every
  // time, one key in so many slower than the others, and the memory is
  // what a setting and the room take. `left_behind()` says how far the
  // room is used, for a host that would rather set when the hand rests.
  // `laid` of every answer -- of `set` and `type` too -- is how many pages
  // the layout set for it: those of the page sequences the change is in
  // where they could be set by themselves, a multiple of the document's
  // where it was laid out.
  async change(args, { parent, at, was, now }, { most = this.room } = {}) {
    if (!this.typable || !this.library.instance) return { status: 'whole', stdout: '', stderr: '' };
    const shift = was !== now ? { at, was, now } : null;
    // (the room reserved is what the changes may leave where less than
    // `room` could be had: behind it the memory grows, and a page may not
    // have what it grows by)
    if (this.roomy > 0 && most > this.roomy) most = this.roomy;
    // The changes have left what they may, or one like the largest so far
    // would not fit into what is left of the room: the memory is given
    // back by setting the document whole -- here, so that whoever asked
    // for a change gets the answer of one.
    if (this.left_behind() > most) return this.#anew(args, shift);
    if (most <= this.roomy && (this.library.memory_bytes() > this.size || this.top + this.step + (this.step >>> 1) > this.size)) return this.#anew(args, shift);
    this.typable = false;
    const run = await this.library.call('dazzle_change', this.#lay(args).at, args.length, parent, at, was, now);
    if (run.status !== 0) {
      // (the instance is gone -- no memory to be had, a trap: the document
      // is set whole in a new one, which says what it is)
      this.bytes = null;
      const set = await this.#anew(args, shift);
      if (set.status !== 0) return { status: run.status, stdout: run.stdout + set.stdout, stderr: run.stderr + set.stderr, head: '', count: 0, changed: [] };
      return { ...set, failed: run.status };
    }
    // (where elements came or went, a page the engine wrote is said even
    // if it reads as it did: its indexes are those of now, and every page
    // NOT said has the indexes of before -- moved when asked for)
    const read = run.value === 0 ? this.#read(shift !== null) : null;
    if (!read) return { status: 'whole', stdout: run.stdout, stderr: run.stderr };
    this.typable = true;
    const resumed = (await this.library.call('dazzle_resumed')).value === 1;
    const declared = (await this.library.call('dazzle_declared')).value !== 1;
    const top = await this.#top();
    this.step = Math.max(this.step, top - this.top);
    this.top = Math.max(this.top, top);
    if (shift) {
      const said = new Set(read.changed.map(([number]) => number));
      for (let i = 0; i < this.held.length; i++) if (!said.has(i)) (this.moves[i] ??= []).push(shift);
    }
    return { status: 0, stdout: run.stdout, stderr: run.stderr, resumed, declared, shift, laid: await this.#laid(), ...read };
  }

  // The own characters of `element` from `from` on, `count` of them -- all
  // its text between two of its child elements, or between one and an end
  // of it -- are now `text`; (element, 0, 0, text) is the first text of an
  // element that had none, the paragraph the Enter key just made: it goes
  // into the paragraph made for the element. { status: 0, head, count, changed, laid } with
  // the pages set again; { status: 'whole' } where that is not to be had
  // from what is kept, and nothing is changed -- where the builder refuses
  // the key, where no builder is kept at all (a stylesheet with an
  // indirect sosofo: its document is run twice and none stays), and where
  // the run ended the instance (`failed` says with what): the setting
  // that follows makes a new one. Any other status (2: the description
  // could not be written; 'no page description') is a failure AFTER the
  // builder took the key: the session is good for nothing but a setting
  // then, and says 'whole' to the next key. So the answers of a key are
  // one family with those of `change`: 0, or the document is to be set.
  async type(element, from, count, text) {
    if (!this.typable || !this.library.instance) return { status: 'whole', stderr: '' };
    const laid = this.library.put(text);
    const run = await this.library.call('dazzle_type', element, from, count, laid.at, laid.length);
    if (run.status !== 0) {
      // (the instance is gone -- no memory to be had, a trap: not to be
      // had from what is kept, and the setting that follows makes a new
      // one; `failed` says what the run ended with)
      this.bytes = null;
      this.typable = false;
      return { status: 'whole', stderr: '', failed: run.status, said: run.stderr };
    }
    if (run.value === 1) return { status: 'whole', stderr: run.stderr };
    // (nothing is kept to set it with: said once, and not asked again
    // before the next setting)
    if (run.value === -1) {
      this.typable = false;
      return { status: 'whole', stderr: run.stderr };
    }
    const read = run.value === 0 ? this.#read() : null;
    if (!read) {
      this.typable = false;
      return { status: run.value !== 0 ? run.value : 'no page description', stderr: run.stderr };
    }
    return { status: 0, stderr: run.stderr, laid: await this.#laid(), ...read };
  }
}
