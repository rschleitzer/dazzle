#!/usr/bin/env bash
# tests/sgml/wasm.sh — the SGML corpus against the parser as a web page runs it.
#
#   tests/sgml/wasm.sh [scalyc-binary]
#
# Builds onsgmls for wasm32-wasip1 (web/build.sh, into a scratch
# directory) and replays the whole corpus (tests/sgml/run.sh) through the WASI
# host of a page — its file system in memory, standard input and output handed
# in and out as bytes —, driven from the command line by the host's run.mjs,
# which reads a file from the disk the first time the parser names it and
# writes back what the parser wrote (the -t RAST files). The same models, the
# same goldens as the native binary.
#
# Needs a wasi-sdk and node; SKIPPED by name without either.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"

# a node that STARTS: one that is merely there can abort in the loader
NODE=$(tests/node.sh) || { echo "sgml (wasm): SKIP (no node that starts, to run the page's host)"; exit 0; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
web/build.sh onsgmls "$TMP" "${1:-}" > "$TMP/build.out" 2>&1
case $? in
  0) ;;
  3) echo "sgml (wasm): SKIP ($(tail -1 "$TMP/build.out"))"; exit 0 ;;
  *) cat "$TMP/build.out"; exit 1 ;;
esac
# On Windows the shell hands node every argument that looks like a path
# as a Windows one, the program's name too, and the suites compare the
# name they started it under: that argument is kept as it is
# (MSYS2_ARG_CONV_EXCL, by prefix), and the two files node opens are
# named the Windows way here already.
HOST="$TMP"
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) HOST=$(cygpath -m "$TMP") ;; esac
printf '#!/bin/bash\nMSYS2_ARG_CONV_EXCL="$0" exec "%s" --no-warnings %s/run.mjs --argv0 "$0" %s/onsgmls.wasm "$@"\n' "$NODE" "$HOST" "$HOST" > "$TMP/onsgmls"
chmod 755 "$TMP/onsgmls"
tests/sgml/run.sh "$TMP/onsgmls"
