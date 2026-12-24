// The parser as a page runs it: one instance, one run.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const web = process.env.DAZZLE_WEB;
const { MemoryFiles, Wasi } = await import(pathToFileURL(join(web, 'wasi.mjs')));
const module = await WebAssembly.compile(readFileSync(join(web, 'onsgmls.wasm')));

// The files of the page: a document and its document type.
const files = new MemoryFiles({
  '/work/memo.sgm': readFileSync('memo.sgm'),
  '/work/memo.dtd': readFileSync('memo.dtd'),
});

const wasi = new Wasi({ args: ['onsgmls', 'memo.sgm'], cwd: '/work', files });
const instance = await WebAssembly.instantiate(module, wasi.imports());
const status = wasi.start(instance);

console.log('exit', status);
console.log(wasi.stdout_text() + wasi.stderr_text());
