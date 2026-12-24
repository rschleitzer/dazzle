#!/usr/bin/env bash
# tests/lsp/vscode.sh — the extension in a Visual Studio Code.
#
#   VSCODE=<the editor's program> tests/lsp/vscode.sh [scalyc-binary]
#
# Starts the editor named -- its program, on a Mac the one in
# "Visual Studio Code.app/Contents/MacOS" -- with the extension of
# editors/vscode, a profile of its own in a scratch directory and a copy of
# tests/lsp/data as its folder, and asks it there what a reader of a
# stylesheet asks (vscode.js). No extension is installed anywhere and no
# profile but the scratch one is read or written; a window opens while it
# runs. It is not part of tests/run.sh: an editor to start is nobody's to
# assume. SKIPPED by name without VSCODE, or without `npm ci` done in
# editors/vscode.
#
# DSSSLLS_PREBUILT=<binary> and DAZZLE_PREBUILT=<binary> are taken instead
# of building the server and the engine. The scratch directory is made by
# mktemp: the editor listens on a socket in its profile, whose path must be
# short (TMPDIR names where).

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
cd "$ROOT"
[ -n "${VSCODE:-}" ] && [ -x "$VSCODE" ] || { echo "dssslls-vscode: SKIP (VSCODE does not name the editor's program)"; exit 0; }
[ -d editors/vscode/node_modules/vscode-languageclient ] || { echo "dssslls-vscode: SKIP (npm ci was not run in editors/vscode)"; exit 0; }
# shellcheck disable=SC1091
. tests/toolchain.sh "${1:-}" || exit 2
set -u

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
ulimit -s 65520 2>/dev/null
SERVER="${DSSSLLS_PREBUILT:-}"
if [ -z "$SERVER" ]; then
  SERVER="$WORK/dssslls"
  if ! "$SCALY" build "packages/dssslls/$(tools/version.sh dssslls)/programs/dssslls.scaly" --release -o "$SERVER" > "$WORK/build.log" 2>&1; then
    echo "dssslls-vscode: FAIL (build)"; tail -8 "$WORK/build.log"; exit 1
  fi
fi
if ! tests/dazzle/build-cli.sh "$WORK/dazzle" > "$WORK/engine.log" 2>&1; then
  echo "dssslls-vscode: FAIL (the engine's build)"; tail -8 "$WORK/engine.log"; exit 1
fi

mkdir -p "$WORK/folder/.vscode" "$WORK/p" "$WORK/x"
cp tests/lsp/data/* upstream/pubtext/xml.dcl "$WORK/folder/"
cat > "$WORK/folder/.vscode/settings.json" <<SETTINGS
{ "dsssl.server": "$SERVER", "dsssl.engine": "$WORK/dazzle", "dsssl.document": "doc.xml", "dsssl.declaration": "xml.dcl", "dsssl.checkOnSave": false }
SETTINGS
DSSSL_VSCODE_OUT="$WORK/out" DSSSL_VSCODE_ENGINE=1 "$VSCODE" "$WORK/folder" \
  --extensionDevelopmentPath="$ROOT/editors/vscode" --extensionTestsPath="$HERE/vscode.js" \
  --user-data-dir "$WORK/p" --extensions-dir "$WORK/x" \
  --disable-workspace-trust --skip-welcome --skip-release-notes --disable-telemetry --disable-updates --no-sandbox \
  > "$WORK/editor.log" 2>&1
rc=$?
if [ -f "$WORK/out" ]; then
  cat "$WORK/out"
  grep -q "^dssslls-vscode: PASS" "$WORK/out"; exit $?
fi
echo "dssslls-vscode: FAIL (the editor ended with $rc and said nothing of the checks)"; grep -v "^\[" "$WORK/editor.log" | tail -8 | cut -c1-300
exit 1
