#!/usr/bin/env bash
# book/examples/run.sh -- run every example of The dazzle Book and hold what
# the engine gives against what the book shows.
#
#   book/examples/run.sh [--record] [directory ...]
#
#   DAZZLE      the engine (default: the dazzle on the PATH)
#   XML_DCL     the SGML declaration for XML (default: upstream/pubtext/xml.dcl
#               of this repository)
#   DSSSLLS     the language server (default: the dssslls on the PATH)
#   DAZZLE_WEB  a directory with the programs built for a web page (what
#               web/build.sh dazzle, dssslls and onsgmls write into one
#               directory); the commands find it under that name
#   INSTALL_SH  the installation script (default: install.sh of this
#               repository)
#
# A directory holds the examples of one chapter, of any of the three books
# (the number before its name was the chapter's when the directory was made,
# and stays):
#
#   name.cmd         one command line, as the book prints it; it is run by
#                    the shell in a scratch copy of the directory, with
#                    xml.dcl laid beside the files and dazzle on the PATH.
#                    A command that is about the books themselves finds
#                    their directory, book/ of this tree, in DAZZLE_BOOK
#   needs            optional: what the directory needs beyond the engine,
#                    a word a line -- dssslls, node, python3, web (DAZZLE_WEB
#                    and node), install (the installation script, which is
#                    then laid beside the files as install.sh). A directory
#                    whose need is not met is skipped by name
#   expected/        what the commands of the directory leave behind:
#     name.out       what name.cmd wrote to the standard output (no file:
#                    nothing)
#     name.err       what it wrote to the standard error (no file: nothing)
#     <file>         a file a command wrote, at the place it wrote it
#
# A PDF a command writes is not compared -- it holds the fonts of the
# machine it was set on -- but must be there and begin as a PDF does.
#
# --record writes expected/ anew from what the engine gives now: for looking
# at with a diff after the engine changed, not for making a failure go away.

HERE="$(cd "$(dirname "$0")" && pwd)"
RECORD=
if [ "${1:-}" = "--record" ]; then RECORD=1; shift; fi

DAZZLE="${DAZZLE:-$(command -v dazzle || true)}"
if [ -z "$DAZZLE" ] || [ ! -x "$DAZZLE" ]; then
  echo "examples: no dazzle on the PATH (or set DAZZLE)" >&2; exit 2
fi
XML_DCL="${XML_DCL:-$HERE/../../upstream/pubtext/xml.dcl}"
if [ ! -f "$XML_DCL" ]; then
  echo "examples: no xml.dcl at $XML_DCL (set XML_DCL)" >&2; exit 2
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/bin"
ln -s "$(cd "$(dirname "$DAZZLE")" && pwd)/$(basename "$DAZZLE")" "$WORK/bin/dazzle"
DSSSLLS="${DSSSLLS:-$(command -v dssslls || true)}"
if [ -n "$DSSSLLS" ] && [ -x "$DSSSLLS" ]; then
  ln -s "$(cd "$(dirname "$DSSSLLS")" && pwd)/$(basename "$DSSSLLS")" "$WORK/bin/dssslls"
else
  DSSSLLS=
fi
export PATH="$WORK/bin:$PATH"
export DAZZLE_WEB="${DAZZLE_WEB:-}"
export DAZZLE_BOOK="$(cd "$HERE/.." && pwd)"
INSTALL_SH="${INSTALL_SH:-$HERE/../../install.sh}"

# met <word>: is what a directory needs there?
met() {
  case "$1" in
    dssslls) [ -n "$DSSSLLS" ] ;;
    node)    command -v node > /dev/null ;;
    python3) command -v python3 > /dev/null ;;
    web)     [ -n "$DAZZLE_WEB" ] && [ -f "$DAZZLE_WEB/engine.wasm" ] && command -v node > /dev/null ;;
    install) [ -f "$INSTALL_SH" ] ;;
    *)       false ;;
  esac
}

if [ $# -gt 0 ]; then
  DIRS=("$@")
else
  DIRS=()
  for d in "$HERE"/*/; do DIRS+=("$(basename "$d")"); done
fi

failed=0; ran=0; skipped=
for name in "${DIRS[@]}"; do
  name="${name%/}"
  src="$HERE/$name"
  [ -d "$src" ] || { echo "examples: no directory $name" >&2; exit 2; }
  lack=
  if [ -f "$src/needs" ]; then
    while IFS= read -r word; do
      [ -n "$word" ] || continue
      met "$word" || lack="$lack $word"
    done < "$src/needs"
  fi
  if [ -n "$lack" ]; then
    echo "$name: SKIPPED (no$lack)"; skipped="$skipped $name"; continue
  fi
  run="$WORK/$name"
  mkdir "$run"
  # the files of the example, without what is expected of it
  ( cd "$src" && find . -path ./expected -prune -o -type f -print ) | sed 's|^\./||' | sort > "$WORK/inputs"
  while IFS= read -r f; do
    mkdir -p "$run/$(dirname "$f")"; cp "$src/$f" "$run/$f"
  done < "$WORK/inputs"
  cp "$XML_DCL" "$run/xml.dcl"
  given='xml\.dcl'
  if [ -f "$src/needs" ] && grep -q -x install "$src/needs"; then
    cp "$INSTALL_SH" "$run/install.sh"; given='xml\.dcl\|install\.sh'
  fi
  for cmd in "$src"/*.cmd; do
    [ -f "$cmd" ] || continue
    base="$(basename "$cmd" .cmd)"
    ( cd "$run" && sh "./$base.cmd" > "$base.out" 2> "$base.err" )
    [ -s "$run/$base.out" ] || rm -f "$run/$base.out"
    [ -s "$run/$base.err" ] || rm -f "$run/$base.err"
    ran=$((ran + 1))
  done
  # what the commands left behind: every file that was not there before
  ( cd "$run" && find . -type f | sed 's|^\./||' | sort ) | grep -v -x "$given" | comm -23 - "$WORK/inputs" > "$WORK/made"
  if [ -n "$RECORD" ]; then
    rm -rf "$src/expected"
    while IFS= read -r f; do
      case "$f" in *.pdf) continue ;; esac
      mkdir -p "$src/expected/$(dirname "$f")"; cp "$run/$f" "$src/expected/$f"
    done < "$WORK/made"
    echo "$name: recorded"
    continue
  fi
  ok=1
  while IFS= read -r f; do
    case "$f" in
      *.pdf)
        if [ "$(head -c 5 "$run/$f")" != "%PDF-" ]; then
          echo "$name: $f is not a PDF"; ok=0
        fi ;;
      *)
        if [ ! -f "$src/expected/$f" ]; then
          echo "$name: $f was written and is not expected:"; sed 's/^/    /' "$run/$f" | head -20; ok=0
        elif ! diff -u "$src/expected/$f" "$run/$f" > "$WORK/diff"; then
          echo "$name: $f differs:"; sed 's/^/    /' "$WORK/diff" | head -40; ok=0
        fi ;;
    esac
  done < "$WORK/made"
  if [ -d "$src/expected" ]; then
    while IFS= read -r f; do
      if [ ! -f "$run/$f" ]; then echo "$name: $f was expected and not written"; ok=0; fi
    done < <( cd "$src/expected" && find . -type f | sed 's|^\./||' )
  fi
  if [ $ok = 1 ]; then echo "$name: ok"; else failed=$((failed + 1)); fi
done

[ -n "$RECORD" ] && exit 0
if [ $failed = 0 ]; then
  echo "examples: $ran commands, all as the book shows them${skipped:+; skipped:$skipped}"
else
  echo "examples: FAIL ($failed directories)"; exit 1
fi
