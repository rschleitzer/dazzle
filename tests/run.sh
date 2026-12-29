#!/usr/bin/env bash
# tests/run.sh — every suite of the port, one line each.
#
#   tests/run.sh [scalyc-binary]     (default: tests/toolchain.sh — the
#                                     installed scalyc, or SCALYC)
#
# Needs this checkout and an installed Scaly (https://scaly.io), nothing else:
# the compiler finds the standard library in its installation and the packages
# opensp and dazzle in ./packages. The goldens are committed; the C++ reference
# programs are only needed to re-bless them.
#
# What runs, in this order:
#
#   dazzle-build   the engine, ONCE (tests/dazzle/build-cli.sh); every dazzle
#                  suite gets it as DAZZLE_PREBUILT
#   dazzle-<d>     the engine's suites, side by side: cli coding engine flowobj
#                  fot framemark grove html mif pdf prims rtf specarena tex
#   dazzle-unit    the engine's self-tests (tests/dazzle/run.sh, `scaly test`)
#   dazzle-wasm    the engine's suites against dazzle as a web page runs it:
#                  built for wasm32-wasip1, under the page's WASI host
#                  (tests/dazzle/wasm.sh; SKIPS without a wasi-sdk or a node that starts)
#   dazzle-origins  where the text of a page comes from (`-t canvas
#                  --origins`): every run of every line against the
#                  characters of its element, asked of the engine a second
#                  way (tests/dazzle/origins.sh; SKIPS without a node)
#   dazzle-resident  the engine as a library, run again and again in ONE
#                  instance (web/engine.scaly, web/engine.mjs): the page
#                  descriptions of the pdf suite a hundred times each, and the
#                  memory they take (tests/dazzle/resident.sh; SKIPS as
#                  dazzle-wasm does)
#   dazzle-session  a document set again and again as it is edited
#                  (`Session` of web/engine.mjs): its pages apart, the
#                  stylesheet read once, keys set from what the engine kept
#                  -- each against a run of the whole document
#                  (tests/dazzle/session.sh; SKIPS as dazzle-wasm does)
#   generated      the tables nobody wrote are what their scripts write:
#                  the message tables, the names of characters, the files
#                  the program carries (tests/generated.sh; SKIPS without
#                  python)
#   release-layout  the two scripts that plan a release and lay it out, against
#                  a stand-in for the hub (tests/release/layout.sh)
#   release-versions  a package's next version: the directory, every
#                  declaration and the number a program says for itself, in a
#                  scratch repository (tests/release/versions.sh; SKIPS
#                  without git)
#   dazzle-long    a long document and a long session, with the stylesheets
#                  for DocBook the book is set with: a key in a book of a
#                  hundred pages lays out its chapter, not the book, and
#                  hundreds of changes are each answered in a memory that
#                  does not grow (tests/dazzle/long.sh; SKIPS as
#                  dazzle-wasm does)
#   dazzle-page    the engine's web page (web/dazzle/) in headless Chrome: set,
#                  drawn, an error shown, the scale changed (tests/dazzle/
#                  page.sh; SKIPS without a wasi-sdk or Chrome)
#   dssslls        the language server for DSSSL, spoken to over its standard
#                  input and output: what it knows of the language against
#                  the engine, every feature on a small specification, no
#                  error where the engine has none (tests/lsp/run.sh; SKIPS
#                  without a node)
#   dssslls-wasm   the same server as a page keeps it: built as a library
#                  for wasm32-wasip1 and handed the protocol's messages one
#                  at a time (web/dssslls.scaly, web/dssslls.mjs;
#                  tests/lsp/wasm.sh; SKIPS without a wasi-sdk or a node)
#   onsgmls-build  the parser's event dumper (tests/sgml/build-onsgmls.sh)
#   sgml           the SGML corpus against it (tests/sgml/run.sh)
#   opensp         the parser's self-tests (tests/opensp/run.sh, `scaly test`)
#   cmscratch      the content-model scratch arena (tests/sgml/cmscratch/run.sh)
#   quiet          onsgmls -s: no ESIS, the same messages (tests/sgml/quiet/run.sh)
#   recorded       an expected result is recorded from the original: the
#                  corpus driver and the matrix suites refuse the port's own
#                  program as a recorder (tests/sgml/recorded/run.sh)
#   sgml-wasm      the SGML corpus against the parser as a web page runs it:
#                  built for wasm32-wasip1, under the page's WASI host
#                  (tests/sgml/wasm.sh; SKIPS without a wasi-sdk or a node that starts)
#   page           the parser's web page (web/onsgmls/) in headless Chrome:
#                  typed into, parsed, read back (tests/sgml/page.sh; SKIPS
#                  without a wasi-sdk or Chrome)
#
# The dazzle suites and the corpus run under SCALY_POISON=1: every released
# page is overwritten, so a read after release faults at its first use instead
# of passing by luck.
#
# Exit status 0 when every suite passed. A failed suite's log stays in the
# directory named at the end; everything else is removed.
#
# Not run here, each for its reason: tests/dazzle/nsweep, perf-survey.sh,
# and memhw.sh are instruments (they measure, minutes of it); tests/sgml/coding
# and the two deviation scripts compare with the C++ reference programs.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
cd "$ROOT"
# shellcheck disable=SC1091
. tests/toolchain.sh "${1:-}" || exit 2
# shellcheck disable=SC1091
. tests/platform.sh || exit 1
set -u

# compiling packages/dazzle recurses deeper than the default 8 MB stack holds
ulimit -s 65520 2>/dev/null || echo "tests/run.sh: could not raise the stack limit to 64 MB — the dazzle build may fail"

LOG="$(mktemp -d)"
rc=0
failed=""

# step <name> <command…>: run it, print `<name>: <its last line>`
step() {
  local name="$1"; shift
  if "$@" > "$LOG/$name.log" 2>&1; then
    echo "$name: $(tail -1 "$LOG/$name.log" | cut -c1-100)"
    return 0
  fi
  echo "$name: FAIL — $LOG/$name.log"
  failed="$failed $name"
  rc=1
  return 1
}

DAZZLE_SUITES="cli coding engine flowobj fot framemark grove html mif pdf prims rtf specarena tex"

if step dazzle-build env DAZZLE_PREBUILT= tests/dazzle/build-cli.sh "$LOG/dazzle"; then
  pids=(); names=()
  for d in $DAZZLE_SUITES; do
    ( DAZZLE_PREBUILT="$LOG/dazzle" SCALY_POISON=1 "tests/dazzle/$d/run.sh" > "$LOG/dazzle-$d.log" 2>&1 ) &
    pids+=($!); names+=("$d")
  done
  for i in "${!pids[@]}"; do
    n="dazzle-${names[$i]}"
    if wait "${pids[$i]}"; then
      echo "$n: $(tail -1 "$LOG/$n.log" | cut -c1-100)"
    else
      echo "$n: FAIL — $LOG/$n.log"; failed="$failed $n"; rc=1
    fi
  done
fi
step dazzle-unit tests/dazzle/run.sh
step dazzle-wasm env SCALY_POISON=1 tests/dazzle/wasm.sh
step dazzle-resident env SCALY_POISON=1 tests/dazzle/resident.sh
step dazzle-session tests/dazzle/session.sh
step dazzle-long tests/dazzle/long.sh
step generated tests/generated.sh
step release-layout tests/release/layout.sh
step release-versions tests/release/versions.sh
step dazzle-origins env SCALY_POISON=1 tests/dazzle/origins.sh
step dazzle-page tests/dazzle/page.sh
step dssslls tests/lsp/run.sh
step dssslls-wasm tests/lsp/wasm.sh

if step onsgmls-build tests/sgml/build-onsgmls.sh "$LOG/onsgmls"; then
  # On a Windows shell $LOG/onsgmls is a bash front end over
  # tests/win32/lf-wrapper.sh; the corpus driver starts the native binary
  # itself (its streams are binary, there is no CR to strip), which costs one
  # process per model instead of a shell.
  sgml_bin="$LOG/onsgmls"
  [ -f "$LOG/onsgmls-native.exe" ] && sgml_bin="$LOG/onsgmls-native.exe"
  step sgml env SCALY_POISON=1 tests/sgml/run.sh "$sgml_bin"
  step opensp tests/opensp/run.sh
  step cmscratch tests/sgml/cmscratch/run.sh "$LOG/onsgmls"
  step quiet tests/sgml/quiet/run.sh "$LOG/onsgmls"
  step recorded tests/sgml/recorded/run.sh "$LOG/onsgmls"
else
  step opensp tests/opensp/run.sh
fi
step sgml-wasm env SCALY_POISON=1 tests/sgml/wasm.sh
step page tests/sgml/page.sh

if [ $rc = 0 ]; then
  rm -rf "$LOG"
  echo "tests: all suites PASS"
else
  rm -f "$LOG/dazzle" "$LOG/dazzle-native.exe" "$LOG/onsgmls" "$LOG/onsgmls-native.exe"
  echo "tests: FAIL —$failed (logs in $LOG)"
fi
exit $rc
