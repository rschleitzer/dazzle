#!/usr/bin/env bash
# tools/release-book.sh — The dazzle Book as a release hands it out: its
# three books, a PDF each, set by the engine from the repository alone --
# in English, and in every other language the tree has them in.
#
#   tools/release-book.sh [outdir]         # default dist/
#
# What it needs: dazzle, on the PATH or named by $DAZZLE -- in a release the
# program that was just built, so setting the books is one more check of
# it --, and python3 for the checks of the chapters.
#
# What it makes, each with a checksum beside it:
#   dazzle-<day>-<commit>-install.pdf     Installation
#   dazzle-<day>-<commit>-user.pdf        the User's Guide
#   dazzle-<day>-<commit>-developer.pdf   the Developer's Guide
# and for every set in another language beside the English one -- of
# book/dazzle-book.de.xml the German one -- the same three once more, the
# language before the ending:
#   dazzle-<day>-<commit>-install.de.pdf, -user.de.pdf, -developer.de.pdf
# The books are those of the set book/dazzle-book.xml, and they are set by
# book/tools/set.sh, the one script that sets them for whoever wants them
# (a site, a release): this one checks, names the files after the release
# and writes the checksums. A book the set has and the list below has not
# stops the script: it would hang on no release. The books are named, the
# languages are found: a set in a language is a document of the tree or it
# is not there, and a tree without one gives the three English files. A
# language has all the books of the list, or the script stops.
#
# A PDF holds the fonts of the machine it was set on, and the script says
# which: the books' stylesheets ask for Times New Roman, Helvetica and Courier
# New, and where those are not, the engine takes the Liberation fonts,
# which have their widths. A release sets them on Linux, in those.
#   RELEASE_BOOK_FONTS   a pattern (grep -E) one of the fonts each book is
#                        set in must match, "Liberation": a machine whose
#                        fonts did not come stops here instead of handing
#                        out books in the fourteen standard ones
#
# Checked: the chapters are what their templates give and the checks beside
# them hold (book/tools/build.py --check); the engine ends with 0 and says
# no error of any book; each PDF is one and has at least the pages asked of
# it below -- numbers to raise with the books, not measures of them.
set -eu
cd "$(dirname "$0")/.."
ROOT="$PWD"
OUT="${1:-dist}"
case "$OUT" in /*) ;; *) OUT="$ROOT/$OUT" ;; esac
fail() { echo "release-book: FAIL — $*"; exit 1; }
DAZZLE="${DAZZLE:-$(command -v dazzle || true)}"
[ -n "$DAZZLE" ] && [ -x "$DAZZLE" ] || fail "no dazzle on the PATH (or \$DAZZLE)"
case "$DAZZLE" in /*) ;; *) DAZZLE="$ROOT/$DAZZLE" ;; esac
command -v python3 > /dev/null 2>&1 || fail "no python3, which holds the chapters against their templates"
DAY="${RELEASE_DAY:-$(git log -1 --format=%cd --date=format:%Y-%m-%d)}"
COMMIT="${RELEASE_COMMIT:-$(git rev-parse --short=7 HEAD)}"
STAMP="$DAY-$COMMIT"
# the books of the set, by what the xml:id of each has behind "book-", and
# the fewest pages each has (tools/release-publish.sh has the same names)
BOOKS="install user developer"
# the languages: English, and one for every book/dazzle-book.<language>.xml
# (small letters, as book/tools/set.sh and book/tools/languages.py have it)
LANGUAGES="en"
for one in book/dazzle-book.*.xml; do
  [ -f "$one" ] || continue
  language="$(basename "$one" .xml | sed 's/^dazzle-book\.//')"
  case "$language" in ''|en|*[!a-z]*) continue ;; esac
  LANGUAGES="$LANGUAGES $language"
done
pages_at_least() { case "$1" in install) echo 15 ;; user) echo 400 ;; developer) echo 100 ;; esac; }

W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
mkdir -p "$OUT" "$W/books"
echo "release-book: The dazzle Book of $STAMP, set by $("$DAZZLE" -v < /dev/null 2>&1 | head -1 | sed 's/.*:I: //') ($LANGUAGES)"
python3 -I book/tools/build.py --check > "$W/check.log" 2>&1 \
  || { grep -v 'as its template gives it' "$W/check.log" | tail -40; fail "the books are not what their templates and their checks say (python3 book/tools/build.py --check)"; }
for language in $LANGUAGES; do
  # (book/tools/set.sh writes the books of another language into a directory
  # of its name, under the names the English files have; the files of a
  # release lie side by side and say the language)
  if [ "$language" = en ]; then from="$W/books"; ending=".pdf"; else from="$W/books/$language"; ending=".$language.pdf"; fi
  DAZZLE="$DAZZLE" SET_PDF_PREFIX= SET_PDF_SUFFIX= SET_FONTS="${RELEASE_BOOK_FONTS:-}" sh book/tools/set.sh pdf "$W/books" "$language" > "$W/books.log" 2>&1 \
    || { tail -14 "$W/books.log"; fail "the books are not set ($language)"; }
  sed 's/^set: /  /' "$W/books.log"
  for book in $BOOKS; do
    [ -f "$from/dazzle-$book.pdf" ] || fail "the set ($language) has no book \"$book\": book/tools/set.sh wrote no dazzle-$book.pdf"
    NAME="dazzle-$STAMP-$book$ending"
    # the pages: the objects of that type (the page tree's own is /Pages)
    pages="$(LC_ALL=C grep -a -o '/Type */Page[^s]' "$from/dazzle-$book.pdf" | wc -l | tr -d ' ')"
    [ "$pages" -ge "$(pages_at_least "$book")" ] || fail "$NAME has $pages pages, and it had more than $(pages_at_least "$book")"
    cp "$from/dazzle-$book.pdf" "$OUT/$NAME"
    ( cd "$OUT" && { command -v sha256sum > /dev/null 2>&1 && sha256sum "$NAME" || shasum -a 256 "$NAME"; } \
        | sed 's/^\([0-9a-f]*\) \*/\1  /' > "$NAME.sha256" )
    echo "release-book: OK -> $OUT/$NAME ($pages pages, $(du -h "$OUT/$NAME" | cut -f1))"
  done
  # (a book the set has and this list has not would hang on no release)
  for one in "$from"/dazzle-*.pdf; do
    case " $BOOKS " in *" $(basename "$one" .pdf | sed 's/^dazzle-//') "*) ;; *) fail "the set ($language) has a book this script does not lay out: $(basename "$one") (BOOKS here and in tools/release-publish.sh)" ;; esac
  done
done
