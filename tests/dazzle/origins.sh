#!/usr/bin/env bash
# tests/dazzle/origins.sh — where the text of a page comes from.
#
#   tests/dazzle/origins.sh [scalyc-binary]
#
# `-t canvas --origins` says for every line of text set where it is and
# which characters of the document it sets. Builds the CLI and holds that
# against the documents of the pdf suite and against origins/all.sgml, which
# uses every way text gets onto a page once: tests/dazzle/origins.mjs has
# what is checked. The characters of the documents are asked of the engine a
# second way for it, through the style language (origins/text.dsl).
#
# ORIGINS_UPDATE=1 writes the golden origins/all.expected.json anew.
# Needs node; SKIPPED by name without it.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
# shellcheck disable=SC1091
. tests/toolchain.sh "${1:-}" || exit 2
set -u

NODE=$(tests/node.sh) || { echo "dazzle-origins: SKIP (no node that starts, to read the page descriptions)"; exit 0; }
OUT="$(mktemp -d)/dazzle"
WORK="$(mktemp -d)"
trap 'rm -rf "$(dirname "$OUT")" "$WORK"' EXIT

if ! tests/dazzle/build-cli.sh "$OUT" > "$OUT.build.log" 2>&1; then
  echo "dazzle-origins: FAIL (build)"; tail -8 "$OUT.build.log"; exit 1
fi

# node starts the program itself: on Windows the binary beside the bash
# front end (build-cli.sh), which node cannot start
BIN="$OUT"
[ -f "$OUT-native.exe" ] && BIN="$OUT-native.exe"
"$NODE" --no-warnings tests/dazzle/origins.mjs "$BIN" tests/dazzle/pdf tests/dazzle/origins "$WORK"
