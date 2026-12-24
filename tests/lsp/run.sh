#!/usr/bin/env bash
# tests/lsp/run.sh — the language server for DSSSL, asked as an editor asks.
#
#   tests/lsp/run.sh [scalyc-binary]
#
# Builds dssslls (packages/dssslls/<version>/programs/dssslls.scaly) and the
# engine, starts the server and speaks the Language Server Protocol to it
# over its standard input and output:
#
#   dssslls-knowledge  what the server knows of the language -- read from the
#                      engine that is linked into it -- and, for every flow
#                      object class and every keyword of a make, whether the
#                      engine takes the pair (knowledge.mjs)
#   dssslls-features   every feature on the specification of tests/lsp/data,
#                      three files that are one stylesheet (features.mjs)
#   dssslls-page       what an editor without a grammar asks: the strings,
#                      numbers, comments and markup among the tokens by
#                      meaning (page.mjs; tests/lsp/wasm.sh asks the same of
#                      the server as a page keeps it)
#   dssslls-names      the file names of Windows -- a drive in a uri, a
#                      server before a path, backslashes in the settings --
#                      and line ends of two characters (names.mjs: on Windows
#                      with that system's own names and the engine started
#                      through cmd.exe, elsewhere by SP_FILENAMES=msdos)
#   dssslls-extension  which programs the entry of the extension for Visual
#                      Studio Code starts, the editor stood in for
#                      (extension.mjs)
#   dssslls-typing     characters put in and taken out at places drawn by
#                      chance, every question asked in between: the server
#                      answers and is still there (typing.mjs)
#   dssslls-corpus     no error where the engine has none: the stylesheets of
#                      book/examples against what the engine said of them,
#                      and, where they are, the DocBook print stylesheets
#                      (DSSSL_STYLESHEETS=<their directory>, else
#                      book/dsssl-stylesheets; they are not in the repository)
#                      with the times of opening them and of a key (corpus.mjs)
#
# DAZZLE_PREBUILT=<binary> is taken for the engine instead of building it.
# Needs node; SKIPPED by name without it. Writes nothing into the tree.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
# shellcheck disable=SC1091
. tests/toolchain.sh "${1:-}" || exit 2
set -u

NODE=$(tests/node.sh) || { echo "dssslls: SKIP (no node that starts, to speak the protocol to the server)"; exit 0; }
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# the engine's package needs a 64 MB stack to compile (tests/dazzle/build-cli.sh)
ulimit -s 65520 2>/dev/null
RELEASE=--release
[ -n "${DAZZLE_NO_OPT:-}" ] && RELEASE=
if ! "$SCALY" build "packages/dssslls/$(tools/version.sh dssslls)/programs/dssslls.scaly" $RELEASE -o "$WORK/dssslls" > "$WORK/build.log" 2>&1; then
  echo "dssslls: FAIL (build)"; tail -8 "$WORK/build.log"; exit 1
fi
if ! tests/dazzle/build-cli.sh "$WORK/dazzle" > "$WORK/engine.log" 2>&1; then
  echo "dssslls: FAIL (the engine's build)"; tail -8 "$WORK/engine.log"; exit 1
fi
ENGINE="$WORK/dazzle"
[ -f "$WORK/dazzle-native.exe" ] && ENGINE="$WORK/dazzle-native.exe"

fail=0
"$NODE" tests/lsp/knowledge.mjs "$WORK/dssslls" "$ENGINE" "$WORK/knowledge" upstream/pubtext/xml.dcl || fail=1
"$NODE" tests/lsp/features.mjs "$WORK/dssslls" tests/lsp/data "$WORK/features" "$ENGINE" || fail=1
"$NODE" tests/lsp/page.mjs "$WORK/dssslls" tests/lsp/data "$WORK/page" || fail=1
"$NODE" tests/lsp/names.mjs "$WORK/dssslls" tests/lsp/data "$WORK/names" "$ENGINE" || fail=1
"$NODE" tests/lsp/extension.mjs editors/vscode "$WORK/extension" || fail=1
mkdir -p "$WORK/typing" && cp tests/lsp/data/* "$WORK/typing/"
LARGE="${DSSSL_STYLESHEETS:-book/dsssl-stylesheets}/print/docbook.dsl"
if [ -f "$LARGE" ]; then
  # a copy: the server reads beside the files, and the suite owns what it reads
  mkdir -p "$WORK/large" && cp -R "$(dirname "$(dirname "$LARGE")")/." "$WORK/large/"
  "$NODE" tests/lsp/typing.mjs "$WORK/dssslls" 300 "$WORK/typing/main.dsl" "$WORK/typing/rules.dsl" "$WORK/typing/lib.dsl" \
    "$WORK/large/print/docbook.dsl" "$WORK/large/print/dbttlpg.dsl" "$WORK/large/print/dbparam.dsl" || fail=1
  "$NODE" tests/lsp/corpus.mjs "$WORK/dssslls" book/examples "$WORK/large/print/docbook.dsl" || fail=1
else
  "$NODE" tests/lsp/typing.mjs "$WORK/dssslls" 300 "$WORK/typing/main.dsl" "$WORK/typing/rules.dsl" "$WORK/typing/lib.dsl" || fail=1
  "$NODE" tests/lsp/corpus.mjs "$WORK/dssslls" book/examples || fail=1
fi
exit $fail
