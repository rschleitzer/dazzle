#!/usr/bin/env bash
# tests/dazzle/resident.sh — the engine run again and again in ONE instance.
#
#   tests/dazzle/resident.sh [scalyc-binary]
#
# Builds dazzle for wasm32-wasip1 (web/build.sh, into a scratch directory)
# and sets the documents of the pdf suite a hundred times each through
# web/engine.mjs: the engine is a library there (engine.wasm), its instance
# stays, and every run is a call of its routine. tests/dazzle/resident.mjs has
# what is checked -- the page descriptions against the goldens of
# tests/dazzle/pdf, the memory, a failed run and a dropped instance. ROUNDS
# sets another number of rounds.
#
# The verdict on the memory does not depend on the shell this is started
# from: the test gives the instances it measures their SCALY_POISON itself
# (resident.mjs says why), so it is the same started by itself and under
# tests/run.sh.
#
# Needs a wasi-sdk and node; SKIPPED by name without either.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"

NODE=$(tests/node.sh) || { echo "dazzle (resident): SKIP (no node that starts, to run the page's host)"; exit 0; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
web/build.sh dazzle "$TMP" "${1:-}" > "$TMP/build.out" 2>&1
case $? in
  0) ;;
  3) echo "dazzle (resident): SKIP ($(tail -1 "$TMP/build.out"))"; exit 0 ;;
  *) cat "$TMP/build.out"; exit 1 ;;
esac

SCALY_HOME="$ROOT" "$NODE" --no-warnings tests/dazzle/resident.mjs "$TMP" tests/dazzle/pdf "${ROUNDS:-100}"
