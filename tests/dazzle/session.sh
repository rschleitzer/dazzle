#!/usr/bin/env bash
# tests/dazzle/session.sh — a document set again and again as it is edited.
#
#   tests/dazzle/session.sh [scalyc-binary]
#
# Builds dazzle for wasm32-wasip1 (web/build.sh, into a scratch directory)
# and holds what `Session` of web/engine.mjs keeps against runs of the whole
# document: the pages apart of the documents of the pdf suite, keys drawn
# by chance in tests/dazzle/session/keys.sgml, each set from what the
# engine kept, and changes that are more than text in sections.sgml, each
# set with what it kept; and the memory over some hundred changes beside a
# document type of two thousand declarations, with room for what they leave
# and without. tests/dazzle/session.mjs has what is checked. KEYS sets
# another number of keys.
#
# Needs a wasi-sdk and node; SKIPPED by name without either.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"

NODE=$(tests/node.sh) || { echo "dazzle (session): SKIP (no node that starts, to run the page's host)"; exit 0; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
web/build.sh dazzle "$TMP" "${1:-}" > "$TMP/build.out" 2>&1
case $? in
  0) ;;
  3) echo "dazzle (session): SKIP ($(tail -1 "$TMP/build.out"))"; exit 0 ;;
  *) cat "$TMP/build.out"; exit 1 ;;
esac

SCALY_HOME="$ROOT" "$NODE" --no-warnings tests/dazzle/session.mjs "$TMP" tests/dazzle/pdf tests/dazzle/session "${KEYS:-150}"
