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
