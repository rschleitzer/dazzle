#!/usr/bin/env bash
# tests/dazzle/long.sh — a long document and a long session.
#
#   tests/dazzle/long.sh [scalyc-binary]
#
# Builds dazzle for wasm32-wasip1 (web/build.sh, into a scratch directory)
# and holds two things of `Session` of web/engine.mjs with the stylesheets
# for DocBook this repository's book is set with (book/docbook): what a key
# costs in a book of some hundred pages, counted in pages laid out -- those
# of its chapter, not those of the book --, and the memory over hundreds
# of changes that are more than text: every one answered as a change, the
# session setting the document whole by itself where the room for what
# they leave is used up, also in a module that cannot have more memory than
# a setting takes and a little. tests/dazzle/long.mjs has what is checked.
# CHANGES sets another number of changes.
#
# Needs a wasi-sdk and node; SKIPPED by name without either.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"

NODE=$(tests/node.sh) || { echo "dazzle (long): SKIP (no node that starts, to run the page's host)"; exit 0; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
web/build.sh dazzle "$TMP" "${1:-}" > "$TMP/build.out" 2>&1
case $? in
  0) ;;
  3) echo "dazzle (long): SKIP ($(tail -1 "$TMP/build.out"))"; exit 0 ;;
  *) cat "$TMP/build.out"; exit 1 ;;
esac

SCALY_HOME="$ROOT" "$NODE" --no-warnings tests/dazzle/long.mjs "$TMP" book "${CHANGES:-300}"
