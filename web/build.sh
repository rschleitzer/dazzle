#!/usr/bin/env bash
# web/build.sh — a program of this repository for a web page.
#
#   web/build.sh onsgmls|dazzle|dssslls out-dir [scalyc-binary]
#     out-dir        where the files go
#     scalyc-binary  compiler to use (default: tests/toolchain.sh — the
#                    installed scalyc, or SCALYC)
#
# Builds the program (packages/opensp/<version>/programs/onsgmls.scaly, or
# packages/dazzle/<version>/programs/dazzle.scaly) for wasm32-wasip1 (`scaly
# build --target wasm32-wasip1 --release`, the wasi-sdk's clang as the C
# compiler) into <out-dir>/<program>.wasm and copies the WASI host a page runs
# it on from the Scaly installation: web/wasi.mjs of its standard library, and
# web/run.mjs, which drives that host from the command line (the gates
# tests/sgml/wasm.sh and tests/dazzle/wasm.sh run their suites through it).
# For dazzle it builds the engine a second time, as a library (web/engine.scaly,
# `scaly build --library`) into <out-dir>/engine.wasm: a page keeps ONE
# instance of that and calls it for every run, through web/engine.mjs of
# this repository and web/library.mjs of the standard library, which go
# beside it.
# dssslls, the language server for DSSSL, is built as a library ONLY
# (web/dssslls.scaly) into <out-dir>/dssslls.wasm: the program waits at its
# standard input for the next message, which a page cannot let a module do,
# so a page keeps the server and hands it one message at a time, through
# web/dssslls.mjs of this repository, which goes beside it with wasi.mjs and
# library.mjs.
# The pages are web/<program>/index.html; web/<program>/build.sh builds into
# its own directory, which is then served over HTTP (a module is not loaded
# from a file: URL).
#
# Needs a wasi-sdk ($WASI_SDK, else ~/opt/wasi-sdk-*); exit 3 without one.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
PROGRAM="${1:?usage: web/build.sh onsgmls|dazzle|dssslls out-dir [scalyc-binary]}"
OUT="${2:?usage: web/build.sh onsgmls|dazzle|dssslls out-dir [scalyc-binary]}"
case "$PROGRAM" in
  onsgmls) package=opensp ;;
  dazzle)  package=dazzle ;;
  dssslls) package=dssslls ;;
  *) echo "web/build.sh: no program $PROGRAM (onsgmls, dazzle or dssslls)"; exit 2 ;;
esac
cd "$ROOT"

# shellcheck disable=SC1091
. tests/toolchain.sh "${3:-}" || exit 2
set -u

wasi="${WASI_SDK:-}"
if [ -z "$wasi" ]; then
  for cand in "$HOME"/opt/wasi-sdk-*; do [ -d "$cand" ] && wasi="$cand"; done
fi
if [ -z "$wasi" ] || [ ! -x "$wasi/bin/clang" ]; then
  echo "$PROGRAM (wasm): no wasi-sdk (set WASI_SDK)"; exit 3
fi

# the Scaly installation: SCALY_HOME, else the one the runtime archive is in
home="${SCALY_HOME:-$(cd "$(dirname "$LIBSCALY")/.." 2>/dev/null && pwd)}"
web=$(ls -d "$home"/packages/scaly/*/web 2>/dev/null | sort -V | tail -1)
if [ -z "$web" ] || [ ! -f "$web/wasi.mjs" ]; then
  echo "$PROGRAM (wasm): FAIL — no web/wasi.mjs in the standard library of $home"; exit 1
fi

mkdir -p "$OUT" || exit 1
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
# the tool's C compiler: the wasi-sdk's clang over its sysroot
# On Windows the clang itself: the tool starts the C compiler through
# cmd.exe, which runs no shell script, and the clang.cfg beside it names
# the same sysroot (the short spelling survives a space in the path)
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) WASI_CC=$(cygpath -ms "$wasi/bin/clang.exe") ;;
  *) printf '#!/bin/sh\nexec "%s/bin/clang" --sysroot="%s/share/wasi-sysroot" "$@"\n' "$wasi" "$wasi" > "$TMP/cc"
     chmod 755 "$TMP/cc"; WASI_CC="$TMP/cc" ;;
esac

# the language server: a library, and what keeps it
if [ "$PROGRAM" = dssslls ]; then
  if [ ! -f "$web/library.mjs" ]; then
    echo "dssslls (wasm): FAIL — no web/library.mjs in the standard library of $home (a Scaly that builds libraries: scaly build --library)"; exit 1
  fi
  if ! SCALY_CC="$WASI_CC" "$SCALY" build --target wasm32-wasip1 --library --release web/dssslls.scaly -o "$OUT/dssslls.wasm" > "$TMP/dssslls.log" 2>&1; then
    echo "dssslls (wasm): FAIL (build of the library)"; tail -8 "$TMP/dssslls.log"; exit 1
  fi
  cp "$web/wasi.mjs" "$web/library.mjs" "$HERE/dssslls.mjs" "$OUT/" || exit 1
  echo "dssslls (wasm): built $OUT/dssslls.wasm ($(wc -c < "$OUT/dssslls.wasm" | tr -d ' ') bytes), the language server as a library, host from $web"
  exit 0
fi

src="packages/$package/$(tools/version.sh $package)/programs/$PROGRAM.scaly"
if ! SCALY_CC="$WASI_CC" "$SCALY" build --target wasm32-wasip1 --release "$src" -o "$OUT/$PROGRAM.wasm" > "$TMP/build.log" 2>&1; then
  echo "$PROGRAM (wasm): FAIL (build)"; tail -8 "$TMP/build.log"; exit 1
fi
cp "$web/wasi.mjs" "$web/run.mjs" "$OUT/" || exit 1
echo "$PROGRAM (wasm): built $OUT/$PROGRAM.wasm ($(wc -c < "$OUT/$PROGRAM.wasm" | tr -d ' ') bytes), host from $web"

# the engine as a library, and what keeps it
if [ "$PROGRAM" = dazzle ]; then
  if [ ! -f "$web/library.mjs" ]; then
    echo "dazzle (wasm): FAIL — no web/library.mjs in the standard library of $home (a Scaly that builds libraries: scaly build --library)"; exit 1
  fi
  if ! SCALY_CC="$WASI_CC" "$SCALY" build --target wasm32-wasip1 --library --release web/engine.scaly -o "$OUT/engine.wasm" > "$TMP/engine.log" 2>&1; then
    echo "dazzle (wasm): FAIL (build of the library)"; tail -8 "$TMP/engine.log"; exit 1
  fi
  cp "$web/library.mjs" "$HERE/engine.mjs" "$OUT/" || exit 1
  echo "dazzle (wasm): built $OUT/engine.wasm ($(wc -c < "$OUT/engine.wasm" | tr -d ' ') bytes), the engine as a library"
fi
