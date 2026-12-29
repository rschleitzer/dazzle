// tests/dazzle/resident.mjs -- the engine run again and again in one instance
// (web/engine.mjs), against the page descriptions the pdf suite froze.
//
//   node resident.mjs <built-dir> <fixtures-dir> [rounds]
//
// <built-dir> holds engine.wasm, wasi.mjs, library.mjs and engine.mjs
// (web/build.sh),
// <fixtures-dir> is tests/dazzle/pdf. The documents are set in groups, one
// instance each -- a group is the documents that share their font files,
// because the environment is the instance's --, and in every round each
// document of the group is set once: a document comes after ANOTHER one in
// the same memory, so what a run leaves behind would show in the next.
//
// Checked: every page description is the golden, byte for byte; a run says
// nothing on standard error; the memory does not grow with the rounds;
// a run that fails answers its status and its messages, and the run after it
// is the golden again with no message; and after the instance is dropped a
// new one sets the same pages.
//
// The memory, and what "does not grow" is measured with. A run gives back
// every page it took, and Scaly's runtime then does one of two things with a
// block larger than a page: it keeps up to four of them, two megabytes
// together, for whoever asks next (as a page has it), or -- with SCALY_POISON
// in the environment -- it hands each back at once. Which four are kept
// depends on the order they were released in, so with keeping the memory of
// an instance comes to rest late and in steps of up to half a megabyte, at a
// round that moves with everything allocated before: the build, the length
// of the directory's name, the environment the instance copies. A measure
// that is to say "no growth" exactly must not see that, so the instances
// measured here are given SCALY_POISON by this test itself, whatever the
// shell that started it has: after the tenth round the memory is then the
// same number to the byte after the last. One group is set once more as a
// page has it, without the variable and with a long variable more: there the
// statement is the runtime's bound -- no more than what it may keep on top
// of the tenth round's memory -- and that the pages are the same.
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import process from 'node:process';
import { pathToFileURL } from 'node:url';

const [built, fixtures, rounds_arg = '100'] = process.argv.slice(2);
if (!built || !fixtures) {
  console.log('usage: node resident.mjs <built-dir> <fixtures-dir> [rounds]');
  process.exit(2);
}
const rounds = Number(rounds_arg);
const { MemoryFiles } = await import(pathToFileURL(resolve(built, 'wasi.mjs')));
const { Engine } = await import(pathToFileURL(resolve(built, 'engine.mjs')));
const module = await WebAssembly.compile(readFileSync(join(built, 'engine.wasm')));
const work = resolve(fixtures);
// on Windows the program sees C:\a\b as /C:/a/b (the memory knows one root)
// and what it reads there is C:/a/b on the disk again; elsewhere the same
const windows = process.platform === 'win32';
const to_wasi = path => windows && /^[A-Za-z]:[\\/]/.test(path) ? '/' + path.replace(/\\/g, '/') : path;
const to_host = path => windows && /^\/[A-Za-z]:(\/|$)/.test(path) ? path.slice(1, 3) + '/' + path.slice(4) : path;
const mem_work = to_wasi(work);

// name, and the directory of its font files as tests/dazzle/pdf/run.sh has it
const GROUPS = [
  { fonts: '', documents: ['book', 'goto', 'footnotes', 'keeps', 'boxes', 'tables', 'numbers', 'wraps', 'names', 'balance'] },
  { fonts: 'fonts', documents: ['fonts', 'kern', 'svg'] },
  { fonts: 'mathfonts', documents: ['math'] },
];

// the disk under the memory: read when the program first names a file,
// nothing written back
function disk_files() {
  const kind = path => {
    try {
      const s = statSync(to_host(path));
      return s.isDirectory() ? 'dir' : s.isFile() ? 'file' : null;
    } catch {
      return null;
    }
  };
  return new MemoryFiles({}, {
    fallback: path => kind(path) === 'file' ? readFileSync(to_host(path)) : kind(path),
    fallback_kind: kind,
    fallback_list: path => {
      try { return readdirSync(to_host(path)); } catch { return []; }
    },
  });
}

const failures = [];
const fail = text => { if (failures.length < 10) failures.push(text); };
let runs = 0, instances = 0, largest = 0, kept_most = 0;

// what the runtime may keep of the blocks a run released (OVERSIZED_KEPT_BYTES
// of Scaly's memory/Page.scaly), for the instance that is measured as a page
// has it
const MAY_KEEP = 2 << 20;
const inherited = Object.fromEntries(Object.entries(process.env)
  .filter(([k]) => k !== 'SCALY_POISON')
  .map(([k, v]) => [k, v.includes(';') ? v : to_wasi(v)]));

// as_a_page: without SCALY_POISON, and with a long variable more
async function measured(group, as_a_page) {
  const files = disk_files();
  const env = { ...inherited, DAZZLE_FONTS: group.fonts, SP_CHARSET_FIXED: 'YES', SP_ENCODING: 'XML',
    ...(as_a_page ? { RESIDENT_PADDING: 'x'.repeat(5000) } : { SCALY_POISON: '1' }) };
  const engine = new Engine(module, { env, cwd: mem_work, files });
  const golden = Object.fromEntries(group.documents.map(d => [d, readFileSync(join(work, d + '.expected.json'))]));
  const set = async d => {
    const out = `${mem_work}/${d}.resident.json`;
    files.forget(out);
    const result = await engine.run(['-t', 'canvas', '-o', `${d}.resident.json`, '-d', `${d}.dsl`, `${d}.sgml`]);
    runs++;
    return { ...result, bytes: files.read(out) };
  };
  const check = (d, r, where) => {
    if (r.status !== 0) return fail(`${d} ${where}: status ${r.status} ${r.stderr.slice(0, 200)}`);
    if (r.stderr !== '') return fail(`${d} ${where}: says ${JSON.stringify(r.stderr.slice(0, 200))}`);
    if (!r.bytes || Buffer.compare(Buffer.from(r.bytes), golden[d]) !== 0) fail(`${d} ${where}: the page description differs`);
  };

  let settled = 0;
  for (let round = 1; round <= rounds; round++) {
    for (const d of group.documents) check(d, await set(d), `round ${round}`);
    if (round === 10) settled = engine.memory_bytes();
  }
  if (as_a_page) {
    // (a leak of two kilobytes a run would be past this bound; a smaller one
    // is the business of the exact measure, which no leak escapes)
    if (rounds > 10 && engine.memory_bytes() > settled + MAY_KEEP)
      fail(`${group.documents.join('+')}, as a page has it: the memory grew from ${settled} bytes after round 10 to ${engine.memory_bytes()} after round ${rounds}, more than the ${MAY_KEEP} the runtime may keep of what was released`);
    kept_most = Math.max(kept_most, engine.memory_bytes() - settled);
  } else if (rounds > 10 && engine.memory_bytes() !== settled)
    fail(`${group.documents.join('+')}: the memory grew from ${settled} bytes after round 10 to ${engine.memory_bytes()} after round ${rounds}, with nothing kept of what a run released (SCALY_POISON is set for the instance): something is not given back`);
  largest = Math.max(largest, engine.memory_bytes());
  if (engine.instances !== 1) fail(`${group.documents.join('+')}: ${engine.instances} instances for ${rounds} rounds`);
  if (as_a_page) {
    instances += engine.instances;
    return;
  }

  // a run that fails: a document that is not one (it exists in the memory
  // only). Its status and its messages are its own, and the next run is a
  // good one again.
  const d = group.documents[0];
  files.write(`${mem_work}/broken.resident.sgml`, '<!DOCTYPE a [<!ELEMENT a - - (#PCDATA)>]><a>x</b>');
  const bad = await engine.run(['-t', 'canvas', '-o', 'broken.resident.json', '-d', `${d}.dsl`, 'broken.resident.sgml']);
  runs++;
  if (bad.status !== 1 || !bad.stderr.includes(':E: ')) fail(`${d}: a broken document answered status ${bad.status} and said ${JSON.stringify(bad.stderr.slice(0, 200))}`);
  check(d, await set(d), 'after a failed run');

  // a new instance sets the same pages
  engine.drop();
  check(d, await set(d), 'in a new instance');
  instances += engine.instances;
}

for (const group of GROUPS) await measured(group, false);
// the group with font files once more, as a page has it
await measured(GROUPS[1], true);

if (failures.length > 0) {
  for (const f of failures) console.log('dazzle (resident): FAIL ' + f);
  process.exit(1);
}
const documents = GROUPS.reduce((n, g) => n + g.documents.length, 0);
console.log(`dazzle (resident): PASS (${documents} documents, ${runs} runs in ${instances} instances, no memory grown after round 10, at most ${(largest / 1048576).toFixed(1)} MB; as a page has it, ${kept_most} bytes more at the end, of ${MAY_KEEP} the runtime may keep)`);
