#!/usr/bin/env bash
# tools/release-book.sh — The dazzle Book as a PDF, set by the engine from
# the repository alone.
#
#   tools/release-book.sh [outdir]         # default dist/
#
# What it needs: dazzle, on the PATH or named by $DAZZLE -- in a release the
# program that was just built, so setting the book is one more check of it.
#
# What it makes: dazzle-book-<day>-<commit>.pdf, with a checksum beside it.
# The PDF holds the fonts of the machine it was set on, and the script says
# which: the book's stylesheets ask for Times New Roman, Helvetica and
# Courier New, and where those are not, the engine takes the Liberation
# fonts, which have their widths. A release sets it on Linux, in those.
#
# Checked: the engine ends with 0 and says no error, and the PDF has at
# least the pages it had when this was written.
set -eu
cd "$(dirname "$0")/.."
ROOT="$PWD"
OUT="${1:-dist}"
case "$OUT" in /*) ;; *) OUT="$ROOT/$OUT" ;; esac
DAZZLE="${DAZZLE:-$(command -v dazzle || true)}"
[ -n "$DAZZLE" ] && [ -x "$DAZZLE" ] || { echo "release-book: FAIL — no dazzle on the PATH (or \$DAZZLE)"; exit 1; }
case "$DAZZLE" in /*) ;; *) DAZZLE="$ROOT/$DAZZLE" ;; esac
DAY="${RELEASE_DAY:-$(git log -1 --format=%cd --date=format:%Y-%m-%d)}"
COMMIT="${RELEASE_COMMIT:-$(git rev-parse --short=7 HEAD)}"
NAME="dazzle-book-$DAY-$COMMIT.pdf"
PAGES_AT_LEAST=400

W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
mkdir -p "$OUT"
echo "release-book: $NAME, set by $("$DAZZLE" -v < /dev/null 2>&1 | head -1 | sed 's/.*:I: //')"
( cd book && SP_ENCODING=utf-8 "$DAZZLE" -t pdf -o "$W/$NAME" -d style/dazzle-book.dsl docbook/xml.dcl dazzle-book.xml ) > "$W/book.log" 2>&1 \
  || { tail -12 "$W/book.log"; echo "release-book: FAIL — the engine did not set the book"; exit 1; }
if grep -q ':E: ' "$W/book.log"; then
  grep ':E: ' "$W/book.log" | head -12
  echo "release-book: FAIL — the engine says errors of the book"; exit 1
fi
[ "$(head -c 5 "$W/$NAME")" = "%PDF-" ] || { echo "release-book: FAIL — what was written is no PDF"; exit 1; }
# the pages: the objects of that type (the page tree's own is /Pages)
pages="$(LC_ALL=C grep -a -o '/Type */Page[^s]' "$W/$NAME" | wc -l | tr -d ' ')"
[ "$pages" -ge "$PAGES_AT_LEAST" ] || { echo "release-book: FAIL — $pages pages, and it had more than $PAGES_AT_LEAST"; exit 1; }
[ -s "$W/book.log" ] && { echo "release-book: the engine said:"; head -5 "$W/book.log" | sed 's/^/  /'; }
# the fonts it is set in: those of this machine, embedded (the name of each
# behind the six letters of its subset)
fonts="$(LC_ALL=C grep -a -o '/BaseFont */[A-Za-z0-9+_-]*' "$W/$NAME" | sed 's|^/BaseFont */||; s|^[A-Z]\{6\}+||' | sort -u | tr '\n' ' ')"
echo "release-book: set in ${fonts:-fonts the file does not name in the clear}"
cp "$W/$NAME" "$OUT/$NAME"
( cd "$OUT" && { command -v sha256sum > /dev/null 2>&1 && sha256sum "$NAME" || shasum -a 256 "$NAME"; } \
    | sed 's/^\([0-9a-f]*\) \*/\1  /' > "$NAME.sha256" )
echo "release-book: OK -> $OUT/$NAME ($pages pages, $(du -h "$OUT/$NAME" | cut -f1))"
