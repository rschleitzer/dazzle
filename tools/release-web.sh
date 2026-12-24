#!/usr/bin/env bash
# tools/release-web.sh — the programs of this repository for a web page, as
# one archive that is the same for every system: WebAssembly modules and the
# modules of JavaScript that keep them.
#
#   tools/release-web.sh [outdir]          # default dist/
#
# What it needs: scaly (on the PATH or $SCALY, with scalyc beside it), a
# wasi-sdk ($WASI_SDK, else ~/opt/wasi-sdk-*), node to check the result.
#
# What it makes: dazzle-<day>-<commit>-web.tar.gz, with a checksum beside it
# -- web/build.sh for the three programs into one directory, and beside
# them the licence, the SGML declaration for XML, and a README that says
# how a page takes them in:
#
#   dazzle.wasm     the engine as the program it is on a command line
#   engine.wasm     the engine as a library: one instance, called for every run
#   engine.mjs      what keeps that instance (Engine, Session)
#   onsgmls.wasm    the parser
#   dssslls.wasm    the language server as a library
#   dssslls.mjs     what keeps it and speaks the protocol to it (Server)
#   wasi.mjs        the WASI host of a page, with its files in memory
#   library.mjs     what calls a library's routines
#   run.mjs         the same host driven from a command line, under node
#   pages.mjs       pages drawn on a canvas from the engine's page description
#
# Checked before it is packed: the engine's program sets the first document
# of the book under node, to the flow object tree the native program wrote;
# the language server answers as a page asks it (tests/lsp/page.mjs).
set -eu
cd "$(dirname "$0")/.."
ROOT="$PWD"
ulimit -s 65520 2> /dev/null || true
OUT="${1:-dist}"
case "$OUT" in /*) ;; *) OUT="$ROOT/$OUT" ;; esac

SCALY="${SCALY:-$(command -v scaly || true)}"
[ -n "$SCALY" ] && [ -x "$SCALY" ] || { echo "release-web: FAIL — no scaly on the PATH (or \$SCALY)"; exit 1; }
case "$SCALY" in /*) ;; *) SCALY="$ROOT/$SCALY" ;; esac
# the compiler beside the tool, as tests/toolchain.sh names it
SCALYC="${SCALYC:-$(dirname "$SCALY")/scalyc}"
[ -x "$SCALYC" ] || { echo "release-web: FAIL — no scalyc beside $SCALY (or \$SCALYC)"; exit 1; }
NODE="$(tests/node.sh)" || { echo "release-web: FAIL — no node that starts, to check the modules with"; exit 1; }

DAY="${RELEASE_DAY:-$(git log -1 --format=%cd --date=format:%Y-%m-%d)}"
COMMIT="${RELEASE_COMMIT:-$(git rev-parse --short=7 HEAD)}"
NAME="dazzle-$DAY-$COMMIT-web"

W="$(mktemp -d)"
V="$(tools/version.sh dazzle)"
# the version line, as tools/release.sh stamps it
STAMPED="packages/dazzle/$V/dazzle/Cli.scaly"
cp "$STAMPED" "$W/Cli.scaly.kept"
trap 'cp "$W/Cli.scaly.kept" "$ROOT/$STAMPED"; rm -rf "$W"' EXIT
echo "release-web: $NAME"
grep -q "^    StringC(\"$V\")\$" "$STAMPED" || { echo "release-web: FAIL — the version line of $STAMPED is not where it was"; exit 1; }
sed "s|^    StringC(\"$V\")\$|    StringC(\"$V $DAY $COMMIT\")|" "$W/Cli.scaly.kept" > "$STAMPED"

export SCALY_CACHE="$W/cache"
D="$W/$NAME"
mkdir -p "$D"
for program in onsgmls dazzle dssslls; do
  web/build.sh "$program" "$D" "$SCALYC" > "$W/$program.log" 2>&1 || {
    rc=$?
    tail -12 "$W/$program.log"
    [ "$rc" = 3 ] && echo "release-web: FAIL — no wasi-sdk (set WASI_SDK)" || echo "release-web: FAIL — the build of $program for a page"
    exit 1
  }
  tail -1 "$W/$program.log"
done
cp web/dazzle/pages.mjs LICENSE upstream/pubtext/xml.dcl "$D/"
printf 'dazzle %s %s %s for a web page\nhttps://github.com/rschleitzer/dazzle\n' "$V" "$DAY" "$COMMIT" > "$D/VERSION"
cat > "$D/README.md" <<'README'
# dazzle for a web page

The programs of [dazzle](https://github.com/rschleitzer/dazzle) as
WebAssembly, with the modules that keep them. Serve this directory over
HTTP (a module is not loaded from a `file:` address) and take in what the
page needs:

```js
import { MemoryFiles } from './wasi.mjs';
import { Engine } from './engine.mjs';

const module = await WebAssembly.compileStreaming(fetch('engine.wasm'));
const files = new MemoryFiles({ '/work/xml.dcl': dcl, '/work/letter.dsl': sheet, '/work/letter.xml': letter });
const engine = new Engine(module, { cwd: '/work', files, env: { SP_ENCODING: 'utf-8' } });
const { status, stderr } = await engine.run(['-t', 'pdf', '-o', 'letter.pdf', '-d', 'letter.dsl', 'xml.dcl', 'letter.xml']);
files.read('/work/letter.pdf');      // the PDF, as bytes
```

`engine.wasm` is the engine as a library -- one instance, called for every
run; `dazzle.wasm` and `onsgmls.wasm` are the two programs as they are on a
command line (`node run.mjs dazzle.wasm -t fot -d style.dsl xml.dcl
document.xml`). `dssslls.wasm` is the language server for DSSSL as a
library: `Server` of `dssslls.mjs` hands it the messages of the Language
Server Protocol one by one. `pages.mjs` draws pages on a canvas from the
engine's page description. `xml.dcl` is the SGML declaration for XML, the
first file of every run on an XML document.

The README of the repository says the rest, under "In the browser" and "In
a page"; the licence is in `LICENSE`.
README

# checked: the first document of the book, as the native program set it
echo "release-web: checking — the first document of the book under node"
C="$W/check"
mkdir -p "$C"
cp book/examples/01-first-run/hello.dsl book/examples/01-first-run/hello.xml "$D/xml.dcl" "$C/"
( cd "$C" && SP_ENCODING=utf-8 "$NODE" --no-warnings "$D/run.mjs" --argv0 dazzle "$D/dazzle.wasm" -t fot -o hello.fot -d hello.dsl xml.dcl hello.xml ) > "$W/hello.log" 2>&1 \
  || { tail -8 "$W/hello.log"; echo "release-web: FAIL — the engine's module did not set the document"; exit 1; }
cmp -s "$C/hello.fot" book/examples/01-first-run/expected/hello.fot \
  || { diff "$C/hello.fot" book/examples/01-first-run/expected/hello.fot | head -10; echo "release-web: FAIL — the engine's module writes another flow object tree"; exit 1; }
said="$( cd "$C" && "$NODE" --no-warnings "$D/run.mjs" --argv0 dazzle "$D/dazzle.wasm" -v < /dev/null 2>&1 | head -1 | sed 's/.*:I: //' )"
[ "$said" = "\"dazzle\" version \"$V $DAY $COMMIT\"" ] || { echo "release-web: FAIL — the module says: $said"; exit 1; }
echo "release-web: checking — the language server as a page keeps it"
"$NODE" tests/lsp/page.mjs "$D/dssslls.wasm" tests/lsp/data "$W/page" > "$W/page.log" 2>&1 \
  || { tail -8 "$W/page.log"; echo "release-web: FAIL — the language server's module"; exit 1; }
echo "  $(tail -1 "$W/page.log" | cut -c1-100)"

mkdir -p "$OUT"
ARCHIVE="$NAME.tar.gz"
tar -czf "$OUT/$ARCHIVE" -C "$W" "$NAME"
( cd "$OUT" && { command -v sha256sum > /dev/null 2>&1 && sha256sum "$ARCHIVE" || shasum -a 256 "$ARCHIVE"; } \
    | sed 's/^\([0-9a-f]*\) \*/\1  /' > "$ARCHIVE.sha256" )
echo "release-web: OK -> $OUT/$ARCHIVE ($(du -h "$OUT/$ARCHIVE" | cut -f1))"
