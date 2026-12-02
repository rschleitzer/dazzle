// A program run again and again in ONE instance.
//
// wasi.mjs runs an instance once: it calls `_start`, and the program's memory
// holds afterwards what that run left behind. A page that sets a document
// again at every change has a new instance made for every one of them, and
// with it everything the program builds before it gets to its work. Here the
// instance stays: its constructors run once, and every run after that is a
// call of the program's entry with its arguments -- as `_start` would call
// it, without the end `_start` puts behind it. What a run allocated it has
// given back when its entry returns (a Scaly program's regions end with the
// functions that made them), so the memory a thousand runs take is the
// memory the largest of them took.
//
//   const engine = new Resident(module, { name: 'dazzle', env, cwd: '/work', files });
//   const { status, stdout, stderr } = await engine.run(['-t', 'canvas', '-d', 'a.dsl', 'a.xml']);
//   files.read('/work/a.json')        // what the run wrote
//   files.write('/work/a.xml', next)  // the next document
//   await engine.run([...])           // the same instance
//
// The module must export `__main_argc_argv`, `__wasm_call_ctors`, `malloc`
// and `free`, as web/build.sh builds it. The files are a MemoryFiles of
// wasi.mjs and stay with the engine: a run reads what is in them then.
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
import { MemoryFiles, Wasi } from './wasi.mjs';

const encoder = new TextEncoder();

export class Resident {
  constructor(module, { name = 'program', env = {}, cwd = '/', files = new MemoryFiles(), recycle_above = 0 } = {}) {
    this.module = module;
    this.name = name;
    this.env = env;
    this.cwd = cwd;
    this.files = files;
    this.recycle_above = recycle_above;
    this.wasi = null;
    this.instance = null;
    // how many instances there were, and how many runs the one there is has done
    this.instances = 0;
    this.runs = 0;
  }

  // the instance, made when a run needs one
  async ready() {
    if (this.instance) return this.instance;
    const wasi = new Wasi({ args: [this.name], env: this.env, cwd: this.cwd, files: this.files });
    const instance = await WebAssembly.instantiate(this.module, wasi.imports(this.module));
    const x = instance.exports;
    for (const needed of ['__main_argc_argv', '__wasm_call_ctors', 'malloc', 'free'])
      if (typeof x[needed] !== 'function')
        throw new Error(`the module does not export ${needed} (build it with web/build.sh)`);
    wasi.memory = x.memory;
    x.__wasm_call_ctors();
    this.wasi = wasi;
    this.instance = instance;
    this.instances++;
    this.runs = 0;
    return instance;
  }

  // the bytes of the program's memory in use, 0 without an instance
  memory_bytes() {
    return this.instance ? this.instance.exports.memory.buffer.byteLength : 0;
  }

  // drop the instance; the next run makes a new one
  drop() {
    this.instance = null;
    this.wasi = null;
  }

  // One run: `args` without the program's name, `stdin` bytes or a string.
  // Answers { status, stdout, stderr } -- the texts of this run alone.
  async run(args = [], { stdin = new Uint8Array() } = {}) {
    const x = (await this.ready()).exports;
    const wasi = this.wasi;
    // a run begins as a program does: nothing written, its input unread, no
    // file open but the streams and the root
    wasi.out = [[], []];
    wasi.stdin_source = stdin;
    wasi.stdin = null;
    wasi.stdin_pos = 0;
    wasi.fds.length = 4;
    wasi.args = [this.name, ...args].map(a => encoder.encode(a + '\0'));

    // argv in the program's memory: the pointers, a null behind them, then
    // the strings. The memory may move when it grows, so every view of it
    // is taken after the malloc.
    const argc = wasi.args.length;
    const bytes = wasi.args.reduce((n, a) => n + a.length, 0);
    const argv = x.malloc(4 * (argc + 1) + bytes);
    if (argv === 0) throw new Error('the program has no memory for its arguments');
    const view = new DataView(x.memory.buffer);
    let at = argv + 4 * (argc + 1);
    wasi.args.forEach((a, i) => {
      view.setUint32(argv + 4 * i, at, true);
      new Uint8Array(x.memory.buffer, at, a.length).set(a);
      at += a.length;
    });
    view.setUint32(argv + 4 * argc, 0, true);

    let status;
    try {
      status = x.__main_argc_argv(argc, argv);
      x.free(argv);
      this.runs++;
    } catch (e) {
      // the program ended itself or was stopped: this instance is over
      status = is_exit(e) ? e.code : 'trap: ' + (e && e.message || e);
      const result = { status, stdout: wasi.stdout_text(), stderr: wasi.stderr_text() };
      this.drop();
      return result;
    }
    const result = { status, stdout: wasi.stdout_text(), stderr: wasi.stderr_text() };
    if (this.recycle_above > 0 && this.memory_bytes() > this.recycle_above) this.drop();
    return result;
  }
}

// wasi.mjs throws its WasiExit for `proc_exit` and does not export the class
function is_exit(e) {
  return e instanceof Error && typeof e.code === 'number' && e.message === 'exit ' + e.code;
}
