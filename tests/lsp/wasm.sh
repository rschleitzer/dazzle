#!/usr/bin/env bash
# tests/lsp/wasm.sh — the language server for DSSSL as a page keeps it.
#
#   tests/lsp/wasm.sh [scalyc-binary]
#
# Builds dssslls as a library for wasm32-wasip1 (web/build.sh dssslls, into a
# scratch directory) and speaks the Language Server Protocol to the module
# through web/dssslls.mjs -- the messages an editor sends over the standard
# input, handed to it one at a time, the files it reads read from the disk
# for it:
#
#   dssslls-features (wasm)  every feature on the specification of
#                            tests/lsp/data (features.mjs), but the commands
#                            that start the engine
#   dssslls-page (wasm)      what a page asks beyond that: the strings,
#                            numbers, comments and markup among the tokens by
#                            meaning; no command named that starts the
#                            engine, and one asked refused (page.mjs)
#   dssslls-typing (wasm)    characters put in and taken out at places drawn
#                            by chance, every question asked in between
#                            (typing.mjs)
#   dssslls-corpus (wasm)    no error where the engine has none in the
#                            stylesheets of book/examples and, where they
#                            are, the DocBook print stylesheets
#                            (DSSSL_STYLESHEETS=<their directory>, else
#                            book/dsssl-stylesheets), with the times of
#                            opening them and of a key (corpus.mjs)
#
# Needs a wasi-sdk and node; SKIPPED by name without either.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"

NODE=$(tests/node.sh) || { echo "dssslls (wasm): SKIP (no node that starts, to run the page's host)"; exit 0; }
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
ulimit -s 65520 2>/dev/null
web/build.sh dssslls "$WORK/web" "${1:-}" > "$WORK/build.out" 2>&1
case $? in
  0) ;;
  3) echo "dssslls (wasm): SKIP ($(tail -1 "$WORK/build.out"))"; exit 0 ;;
  *) cat "$WORK/build.out"; exit 1 ;;
esac
SERVER="$WORK/web/dssslls.wasm"
# each line of a suite says which build it spoke to
said() { sed -e 's/^dssslls-\([a-z]*\):/dssslls-\1 (wasm):/'; }

fail=0
"$NODE" --no-warnings tests/lsp/features.mjs "$SERVER" tests/lsp/data "$WORK/features" | said; [ "${PIPESTATUS[0]}" = 0 ] || fail=1
"$NODE" --no-warnings tests/lsp/page.mjs "$SERVER" tests/lsp/data "$WORK/page" || fail=1
mkdir -p "$WORK/typing" && cp tests/lsp/data/* "$WORK/typing/"
LARGE="${DSSSL_STYLESHEETS:-book/dsssl-stylesheets}/print/docbook.dsl"
if [ -f "$LARGE" ]; then
  mkdir -p "$WORK/large" && cp -R "$(dirname "$(dirname "$LARGE")")/." "$WORK/large/"
  "$NODE" --no-warnings tests/lsp/typing.mjs "$SERVER" 300 "$WORK/typing/main.dsl" "$WORK/typing/rules.dsl" "$WORK/typing/lib.dsl" \
    "$WORK/large/print/docbook.dsl" "$WORK/large/print/dbttlpg.dsl" "$WORK/large/print/dbparam.dsl" | said; [ "${PIPESTATUS[0]}" = 0 ] || fail=1
  "$NODE" --no-warnings tests/lsp/corpus.mjs "$SERVER" book/examples "$WORK/large/print/docbook.dsl" | said; [ "${PIPESTATUS[0]}" = 0 ] || fail=1
else
  "$NODE" --no-warnings tests/lsp/typing.mjs "$SERVER" 300 "$WORK/typing/main.dsl" "$WORK/typing/rules.dsl" "$WORK/typing/lib.dsl" | said; [ "${PIPESTATUS[0]}" = 0 ] || fail=1
  "$NODE" --no-warnings tests/lsp/corpus.mjs "$SERVER" book/examples | said; [ "${PIPESTATUS[0]}" = 0 ] || fail=1
fi
echo "dssslls (wasm): the module is $(wc -c < "$SERVER" | tr -d ' ') bytes"
exit $fail
