#!/usr/bin/env bash
# tests/dazzle/pdf/run.sh — the `-t pdf` backend suite (PdfFOTBuilder).
#
#   tests/dazzle/pdf/run.sh [scalyc-binary]
#
# Builds the CLI and runs it with -t pdf over the fixtures here, byte-diffing
# the PDF against a golden. There is no reference to take the goldens from —
# jade has no PDF backend — so they are this backend's own output, looked at
# page by page when they were frozen (2026-10-05); what the suite proves is
# that the output does not change unnoticed. The file carries no date and no
# identifier, so the same input gives the same bytes.
#
# book: a small book in two simple page sequences (roman and arabic page
# numbers, the second restarting), headers and footers with the page number,
# a table of contents with leaders and current-node-page-number, headings
# kept with the paragraph after them, justified paragraphs, a numbered list
# set with line fields, a table with a header row repeated on its second
# page, cell backgrounds and borders, verbatim text, a rule and a PNG.
#
# fonts: text in a font family found among the files of DAZZLE_FONTS and
# embedded -- two synthetic fonts whose glyphs are rectangles, a regular and
# a bold one -- with characters far beyond code page 1252 and a composed
# glyph; and a family no file has, which is set in a standard font. `book` runs with DAZZLE_FONTS empty, that is with
# no font files at all, so that it does not depend on the fonts of the
# machine.
#
# kern: kern? (ISO/IEC 10179 12.6.11) in a font whose pairs kern
# (fonts/tiny-kern.ttf, the pdf package's): a paragraph that says nothing of
# it, set with every character at its own advance, the same with kern?: #t,
# whose pairs come closer so that it takes a word more into its first line,
# and a sequence that kerns within a paragraph that does not.
#
# math: formulas made of the math flow objects (math-sequence, fraction,
# script, fence, characters with their math class), in a line of text and
# alone in their paragraphs, in a font with a MATH table: the synthetic
# OpenType font of mathfonts/ (CFF outlines, embedded whole), whose MATH
# constants are the k-th value k * 10 -- set apart as boxes, spaced by
# class, the scripts and the fraction placed by those constants.
#
# placed: an external graphic that is a PDF (placed/): the same page as it
# is, asked by its /Rotate to be shown turned by 90, 180 and 270 degrees, and
# a part of it (/CropBox) turned by 90 -- each at the size it is shown in, in
# the PDF by the matrix of its form, in the page description by its "turn".
#
# goto: links within the document -- a contents whose entries go to their
# sections, each on a page of its own (node-list-address): a destination
# named where each section begins, after the section's ID, each entry a link
# to it.
#
# outline: the bookmarks of the file -- every paragraph with a
# heading-level above 0 is an entry going to its first line, and the entries
# nest as the elements do although every heading says level 1: the
# contents, made under the book's title, under the title before the parts; a
# part's title made in a mode; a chapter's and a section's made by the rule
# of their title element, whose entry then stands for the chapter; a title
# outside ASCII; white space as one space; an empty title no entry.
#
# svg: an external graphic that is SVG (drawing.svg), drawn as the page's
# own rectangles, lines and text at the size it is set at, its text in the
# fonts of fonts/ (a family list whose first name no file has).
#
# shapes: one with what a drawing made elsewhere has (emblem.svg) -- a
# viewBox, groups and their transforms, paths with every command of their
# data, rounded rectangles, ellipses, polylines and polygons, what they are
# painted with as attributes and in a style -- drawn as paths of the page:
# displayed, in a line, and stretched and turned in an area.
#
# areas: included-container-areas (ISO/IEC 10179 12.6.16) as the PDF has
# them -- contents cut off at the edge of the area, turned up and down the
# page and scaled, each between a q and its Q.
#
# footnotes: what a page-footnote holds (the extension class of the TeX
# backend) at the foot of the page it is called on, below a separator --
# several of a page in the order they are called in, called in a list, in a
# heading that stays with its paragraph, in the cells and in the head of a
# table that goes on on the next page; a line that goes to the next page
# with its footnote, a page without one, a footnote parted over two pages
# and one whose rest has a page of its own, one called in another, one
# called in the head of the pages, and the separator as the stylesheet
# says it.
#
# keeps: what stays together -- a heading with the table behind it, with a
# listing that stays whole, with a second heading and their paragraph; the
# head of a table with the first row of its body; a listing on one page
# where a page holds it, and broken where it stands where none does; a
# caption that stays with the figure before it (keep-with-previous?) and
# one with the last lines of a paragraph, which is parted before them; the
# last paragraph of a group that stays with what follows; a group and a
# paragraph that stay whole (keep:); and what stays with the next before
# something that is parted or moved -- a row no page holds (a listing with
# its numbers, the one row of a table), with its heading and with the head
# of its table, a listing of which orphan-count: lines stay together, a
# row higher than half a page that goes to the next.
#
# boxes: a box that is displayed -- its border, its background, both, the
# text in it standing in by its own indents and spaces; a box in a box; a
# heading that stays with the box behind it; one over the end of a page,
# closed there and beginning again, and one open there (box-open-end?);
# one that stays whole; boxes in the cells of a table.
#
# tables: tables over pages -- the table's own lines under its last row of
# a page and over its head set again; a word wider than its column parted
# where its line ends; a row higher than a page set in parts, a listing
# and a table in its cells.
#
# numbers: page numbers and columns -- pages numbered i, ii before the
# text, a chapter that begins the numbers anew and one that goes on behind
# it, the contents saying both; an index in two balanced columns
# (page-n-columns), an entry saying a page once for two terms on it and a
# range on one page as that page (page-number-once?); a list in three
# columns under its heading (column-set); a footnote called in the
# columns, across the page.
#
# hyphens: words parted by the patterns of a language (hyphenate?: with
# language:), read from the directory DAZZLE_HYPHENATION names -- here
# patterns/, a handful written for the text under a language that is none
# --: a paragraph whole, parted, with four letters at least on either side
# of a hyphen, in a language without patterns, with no two hyphens in a
# row, by the patterns of a country, and ragged; a word parted otherwise
# than the patterns part it (patterns/hyph-zz.hyp.txt); and a name -- a
# text with break-after-chars: --, which no pattern parts.
#
# wraps: lines kept as they are and broken where they are too long (lines:
# 'asis-wrap) -- the line that goes on indented (asis-wrap-indent:), the
# line that was broken with a character at its end (asis-wrap-char:), a
# listing with neither, with either and with both, a line of one word that
# is parted, and a listing in the cell of a table.
#
# names: a long name in running text -- a line ends in it behind one of
# the characters break-after-chars: names or before one of
# break-before-chars:, with nothing put in (DAZZLE_HYPHENATION,
# tools/release.sh, toggle_list(), book and .xml), and a line that
# ends in a word parted because it is wider than its line has
# word-wrap-char: at its end, with room left for it: the same paragraph
# with neither, with either and with both, justified, what is a place and
# what is none in the narrow cells of a table, the entries of an index, a
# word of the paragraph's own text, and a listing, which has no such places.
#
# balance: columns that are balanced and what stays together -- a letter
# of an index that stays with its first entry is not left at the head of
# the first column with its entries in the second, a block that stays
# whole is not parted for the balance: the columns end at the next height
# at which everything stays, in a set under a title and on the last page
# of a sequence in two columns.
#
# room: the room before a block where what stays with it goes along to
# the next page -- a heading that stays with its paragraph, a paragraph
# that stays with the listing behind it, a heading before a table or a
# group: the block that brought something along is not at the head of
# the page, and the conditional space before it is kept as in the middle
# of one.
#
# bound: a sequence in which no line ends (inhibit-line-breaks?: #t) -- an
# option with its argument, the keys of a combination, which go to the
# next line whole where the same paragraph with nothing said ends a line
# at their blanks; justified; a hyphen between letters, a soft hyphen and
# a place the patterns find, none of them a place there; the places
# break-after-chars: names, none where the sequence inherits them and
# places where it names them itself, its blank held; a sequence wider
# than its line, broken as if nothing were said; one in one, and one in
# it that says #f; in the cells of a table.
#
# heads: a heading that stays with what follows before a group set in
# columns (column-set:) -- it stays with the first lines of the columns:
# where they have no room under it, it goes to the next page with them;
# a letter that stands first in the columns goes with its first entry,
# and the heading with both; where the first lines have room the heading
# stays and the columns go on; before columns that are balanced; a
# heading of two lines; two headings one under the other.
#
# ports: content that reaches the builder through a port -- the head row
# of a table, recorded while the rows are processed -- is set as the same
# content in the body: a rule with line-dash: is dashed, a broken line of
# a listing ends in asis-wrap-char:. What a characteristic says as an
# object is in the record (InheritedC.copy_for_save).
#
# oracle/: XML documents with their stylesheets, one per part of the
# layout that was carried over from Dazzle.Pdf (github.com/rschleitzer/
# dazzle-net) -- each set with -t canvas and no font files, its page
# description byte-diffed against its golden, and where it has elements with
# an ID, the places --locations writes for them against theirs. That they set as Dazzle.Pdf
# sets them is what tools/oracle/compare.py shows, with the system's fonts:
#
#   tools/oracle/compare.py tests/dazzle/pdf/oracle/lines.xml tests/dazzle/pdf/oracle/lines.dsl
#
# Some of them go beyond what Dazzle.Pdf sets: pagemodel, whose line at the
# top of a page of another width is broken for that width (Dazzle.Pdf breaks
# it for the page before); regions -- page models with several regions, the
# ports of the page sequence that fill them and decoration areas (ISO/IEC
# 10179 12.6.4.1, 12.5.3), which Dazzle.Pdf does not have; and widows, with
# columns, lineheights, long and pageheaders -- widow-count and orphan-count
# (12.6.6, 2 each where nothing is said), which Dazzle.Pdf does not heed: it
# breaks a paragraph after any line; areas -- included-container-areas
# (12.6.16), which it does not have either; generated -- what a page
# model generates and decorates with is worked out for each page-sequence
# that uses the model, with the node that is the current one there; and
# indirect -- indirect sosofos (12.5.1) in headers, footers and decoration
# areas: what a procedure makes of the number of the page and of the pages
# of the document (general-indirect-sosofo, number-indirect-sosofo), for
# which the document is set once for its pages and run again with them;
# lastpage -- force-last-page (12.6.3): the blank page a page-sequence gets
# where its last page is not the front or the back page asked for, with what
# its model generates (blank-back-page-model, blank-front-page-model, or the
# model the page would have).
#
# told/: stylesheets over told/doc.xml that are not set as they stand -- a
# port with more than the regions that take it hold, content higher than its
# region, a header or a footer higher than its height, a decoration area
# that is not one inline area, page models that
# are not well made, included-container-areas with more in them than they
# hold or not made as they can be set, a drawing with what is not drawn as
# it stands -- each with what is said of it and the exit code against its
# golden (lazy: nothing is said).
#
# canvas: both again with -t canvas, the same pages as a page description
# (JSON) a canvas draws, byte-diffed against its own golden -- and held
# against the PDF of the same run: as many pages, and one text operation for
# every text the PDF shows (a string, or the array of a text that kerns), so
# the two outputs are one layout.
#
# To freeze a new golden after a deliberate change: run with BLESS=1.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
# shellcheck disable=SC1091
. tests/toolchain.sh "${1:-}" || exit 2
set -u

OUT="$(mktemp -d)/dazzle"
WORK="$(mktemp -d)"
trap 'rm -rf "$(dirname "$OUT")" "$WORK"' EXIT

if ! tests/dazzle/build-cli.sh "$OUT" > "$OUT.build.log" 2>&1; then
  echo "dazzle-pdf: FAIL (build)"; tail -8 "$OUT.build.log"; exit 1
fi

cp "$HERE"/*.sgml "$HERE"/*.dsl "$HERE"/*.png "$HERE"/*.svg "$WORK/"
cp -R "$HERE/fonts" "$WORK/fonts"
cp -R "$HERE/mathfonts" "$WORK/mathfonts"
cp -R "$HERE/patterns" "$WORK/patterns"
cp -R "$HERE/placed" "$WORK/placed"

run_case() { # name [font directories [directories of patterns]]
  local name="$1"
  ( cd "$WORK" && DAZZLE_FONTS="${2:-}" DAZZLE_HYPHENATION="${3:-}" SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML \
      "$OUT" -t pdf -o "$name.out.pdf" -d "$name.dsl" "$name.sgml" 2> "$name.err" )
  local rc=$?
  if [ "$rc" -ne 0 ]; then
    echo "dazzle-pdf: FAIL $name (rc=$rc)"; cat "$WORK/$name.err"; exit 1
  fi
  if [ -s "$WORK/$name.err" ]; then
    echo "dazzle-pdf: FAIL $name (unexpected stderr)"; cat "$WORK/$name.err"; exit 1
  fi
  if [ "${BLESS:-}" = 1 ]; then
    cp "$WORK/$name.out.pdf" "$HERE/$name.expected.pdf"
  fi
  if ! cmp -s "$HERE/$name.expected.pdf" "$WORK/$name.out.pdf"; then
    echo "dazzle-pdf: FAIL $name (pdf differs)"
    cmp "$HERE/$name.expected.pdf" "$WORK/$name.out.pdf" | head -3
    exit 1
  fi

  ( cd "$WORK" && DAZZLE_FONTS="${2:-}" DAZZLE_HYPHENATION="${3:-}" SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML \
      "$OUT" -t canvas -o "$name.out.json" -d "$name.dsl" "$name.sgml" 2> "$name.canvas.err" )
  rc=$?
  if [ "$rc" -ne 0 ] || [ -s "$WORK/$name.canvas.err" ]; then
    echo "dazzle-pdf: FAIL $name canvas (rc=$rc)"; cat "$WORK/$name.canvas.err"; exit 1
  fi
  if [ "${BLESS:-}" = 1 ]; then
    cp "$WORK/$name.out.json" "$HERE/$name.expected.json"
  fi
  if ! cmp -s "$HERE/$name.expected.json" "$WORK/$name.out.json"; then
    echo "dazzle-pdf: FAIL $name (canvas description differs)"
    cmp "$HERE/$name.expected.json" "$WORK/$name.out.json" | head -3
    exit 1
  fi
  local pdf_pages json_pages pdf_texts json_texts
  # counted byte for byte: under a UTF-8 locale grep passes over a line of
  # the PDF whose bytes are no UTF-8 (a standard font's string in code page
  # 1252), and a text there went uncounted
  pdf_pages=$(LC_ALL=C grep -ao '/Type /Page[^s]' "$WORK/$name.out.pdf" | wc -l)
  json_pages=$(LC_ALL=C grep -o '{"width":' "$WORK/$name.out.json" | wc -l)
  pdf_texts=$(LC_ALL=C grep -ao ' T[jJ] ET' "$WORK/$name.out.pdf" | wc -l)
  json_texts=$(LC_ALL=C grep -o '\["text",' "$WORK/$name.out.json" | wc -l)
  if [ "$pdf_pages" -ne "$json_pages" ] || [ "$pdf_texts" -ne "$json_texts" ] || [ "$json_texts" -eq 0 ]; then
    echo "dazzle-pdf: FAIL $name (pdf $pdf_pages pages, $pdf_texts texts; canvas $json_pages pages, $json_texts texts)"
    exit 1
  fi
}

run_case book
run_case fonts fonts
run_case kern fonts
run_case math mathfonts
run_case goto
run_case outline
run_case svg fonts
run_case shapes fonts
run_case placed
# the two outputs of one placed page say the same of it: the size its place
# has, which way it is turned
forms=$(LC_ALL=C grep -a '/Subtype /Form' "$WORK/placed.out.pdf" | sed 's/.*Matrix \[\([^]]*\)\].*/\1/' | awk '{ print ($1 > 0 ? 0 : $2 < 0 ? 90 : $1 < 0 ? 180 : 270) }' | tr '\n' ' ')
turns=$(LC_ALL=C grep -o '"form":{[^}]*}' "$WORK/placed.out.json" | sed -e '/"turn":/!s/.*/0/' -e 's/.*"turn":\([0-9]*\)}$/\1/' | tr '\n' ' ')
drawn=$(LC_ALL=C grep -a ' Do Q$' "$WORK/placed.out.pdf" | awk '{ print $2 * 1000 "x" $5 * 1000 }' | tr '\n' ' ')
placed=$(LC_ALL=C grep -o '\["image",[^]]*\]' "$WORK/placed.out.json" | awk -F, '{ print $4 "x" $5 }' | tr '\n' ' ')
if [ "$forms" != "0 90 180 270 90 " ] || [ "$turns" != "$forms" ] || [ "$drawn" != "80000x40000 40000x80000 80000x40000 40000x80000 20000x60000 " ] || [ "$placed" != "$drawn" ]; then
  echo "dazzle-pdf: FAIL placed (turned in the PDF: $forms; in the page description: $turns; drawn: $drawn; placed: $placed)"
  exit 1
fi
run_case areas
run_case footnotes
run_case keeps
run_case boxes
run_case tables
run_case numbers
run_case hyphens "" patterns
run_case wraps
run_case names
run_case balance
run_case room
run_case bound "" patterns
run_case heads
# Through a port (the head row of a table is recorded and played back):
# what a characteristic says as an object is in the record. The head and
# the body of ports.sgml make the same cell -- two rules with the same
# dashes, and the broken lines of both end in the stylesheet's character.
run_case ports
dashed=$(LC_ALL=C grep -o '"line",[^]]*,\[3000,2000\],0\]' "$WORK/ports.out.json" | wc -l)
signs=$(LC_ALL=C grep -o '"+",\[' "$WORK/ports.out.json" | wc -l)
if [ "$dashed" -ne 2 ] || [ "$signs" -ne 6 ]; then
  echo "dazzle-pdf: FAIL ports ($dashed dashed rules of 2, $signs broken lines with the character at their end of 6: a characteristic read as an object is lost through a port)"
  exit 1
fi

# the documents held against Dazzle.Pdf, read after the SGML declaration of
# XML as onsgmls reads one
for doc in "$HERE"/oracle/*.xml; do
  name=$(basename "$doc" .xml)
  ( cd "$HERE/oracle" && DAZZLE_FONTS= SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML \
      "$OUT" -t canvas -o "$WORK/$name.json" --locations "$WORK/$name.locations.json" \
      -d "$name.dsl" "$ROOT/upstream/pubtext/xml.dcl" "$name.xml" 2> "$WORK/$name.err" )
  rc=$?
  if [ "$rc" -ne 0 ] || [ -s "$WORK/$name.err" ]; then
    echo "dazzle-pdf: FAIL oracle/$name (rc=$rc)"; cat "$WORK/$name.err"; exit 1
  fi
  # where its elements with an ID begin (--locations), kept where it has any
  if [ "${BLESS:-}" = 1 ]; then
    cp "$WORK/$name.json" "$HERE/oracle/$name.expected.json"
    if [ "$(cat "$WORK/$name.locations.json")" != "{}" ]; then
      cp "$WORK/$name.locations.json" "$HERE/oracle/$name.expected-locations.json"
    fi
  fi
  if ! cmp -s "$HERE/oracle/$name.expected.json" "$WORK/$name.json"; then
    echo "dazzle-pdf: FAIL oracle/$name (page description differs)"; exit 1
  fi
  if [ -f "$HERE/oracle/$name.expected-locations.json" ]; then
    if ! cmp -s "$HERE/oracle/$name.expected-locations.json" "$WORK/$name.locations.json"; then
      echo "dazzle-pdf: FAIL oracle/$name (locations differ)"; exit 1
    fi
  elif [ "$(cat "$WORK/$name.locations.json")" != "{}" ]; then
    echo "dazzle-pdf: FAIL oracle/$name (locations without a golden)"; exit 1
  fi
done

# what is told of a stylesheet that is not set as it stands: the messages,
# the program's name taken off, and the exit code
for dsl in "$HERE"/told/*.dsl; do
  name=$(basename "$dsl" .dsl)
  ( cd "$HERE/told" && DAZZLE_FONTS= SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML \
      "$OUT" -t canvas -o "$WORK/told-$name.json" -d "$name.dsl" \
      "$ROOT/upstream/pubtext/xml.dcl" doc.xml 2> "$WORK/told-$name.err" )
  rc=$?
  { echo "exit $rc"; sed 's/^[^:]*:/PROG:/' "$WORK/told-$name.err"; } > "$WORK/told-$name.told"
  if [ "${BLESS:-}" = 1 ]; then
    cp "$WORK/told-$name.told" "$HERE/told/$name.expected"
  fi
  if ! cmp -s "$HERE/told/$name.expected" "$WORK/told-$name.told"; then
    echo "dazzle-pdf: FAIL told/$name"
    diff "$HERE/told/$name.expected" "$WORK/told-$name.told" | head -10; exit 1
  fi
done

# default output name: <docbase>.pdf in the current directory.
( cd "$WORK" && rm -f book.pdf && DAZZLE_FONTS= SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML \
    "$OUT" -t pdf -d book.dsl book.sgml 2> /dev/null )
if ! cmp -s "$HERE/book.expected.pdf" "$WORK/book.pdf"; then
  echo "dazzle-pdf: FAIL default-output-name"; exit 1
fi

# The directories of fonts and of patterns are a list, separated as the
# system separates one: `;` with MS-DOS file names (a Windows process has
# them, SP_FILENAMES says it elsewhere), where a colon belongs to a drive and
# a backslash separates directories; else `:`. The same pages come of either;
# the control is each list read the other way, which finds no file.
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) drive=$(cygpath -w "$WORK") ;;
  *) mkdir "$WORK/c:"; cp -R "$WORK/fonts" "$WORK/patterns" "$WORK/c:/"; drive='c:' ;;
esac
listed() { # document, SP_FILENAMES, the variable, its value: the description, its paths those of fonts/
  ( cd "$WORK" && env DAZZLE_FONTS= DAZZLE_HYPHENATION= SP_FILENAMES="$2" "$3=$4" SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML \
      "$OUT" -t canvas -o listed.json -d "$1.dsl" "$1.sgml" 2>&1 ) || return 1
  sed -E 's|"file":"[^"]*/(fonts/[^"/]*)"|"file":"\1"|g' "$WORK/listed.json"
}
for one in fonts:DAZZLE_FONTS:fonts hyphens:DAZZLE_HYPHENATION:patterns; do
  doc=${one%%:*}; rest=${one#*:}; variable=${rest%%:*}; there=${rest#*:}
  want=$(cat "$HERE/$doc.expected.json")
  if [ "$(listed "$doc" msdos "$variable" "nowhere;$drive\\$there")" != "$want" ]; then
    echo "dazzle-pdf: FAIL $variable is not a list as a system with MS-DOS file names has it"; exit 1
  fi
  if [ "$(listed "$doc" posix "$variable" "nowhere:$there")" != "$want" ]; then
    echo "dazzle-pdf: FAIL $variable is not a list as a POSIX system has it"; exit 1
  fi
  if [ "$(listed "$doc" msdos "$variable" "nowhere:$there")" = "$want" ] || [ "$(listed "$doc" posix "$variable" "nowhere;$there")" = "$want" ]; then
    echo "dazzle-pdf: FAIL $variable is separated by both characters"; exit 1
  fi
done

# A document that sets no page: a PDF has one at least, so no file is made of
# it, and that is what is said, with exit code 1 -- not that a file could not
# be opened; a file of that name stays what it was. The page description of
# such a document is one without a page.
printf '(root (empty-sosofo))\n' > "$WORK/nothing.dsl"
nothing() { ( cd "$WORK" && SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML "$OUT" -t "$1" -o "$2" -d nothing.dsl book.sgml 2> nothing.err ); }
printf 'before' > "$WORK/there.pdf"
for f in nothing.pdf there.pdf; do
  nothing pdf "$f"; rc=$?
  if [ "$rc" -ne 1 ] || [ "$(sed 's/^[^:]*:/PROG:/' "$WORK/nothing.err")" != "PROG:E: output file \"$f\" not written: the document sets no page" ]; then
    echo "dazzle-pdf: FAIL no page (rc=$rc)"; cat "$WORK/nothing.err"; exit 1
  fi
done
if [ -e "$WORK/nothing.pdf" ] || [ "$(cat "$WORK/there.pdf")" != before ]; then
  echo "dazzle-pdf: FAIL no page: a file was made"; exit 1
fi
# after an error that is the reason, that error alone is said
printf '(root (make table-cell))\n' > "$WORK/nothing.dsl"
nothing pdf nothing.pdf; rc=$?
if [ "$rc" -ne 1 ] || [ -e "$WORK/nothing.pdf" ] || ! grep -q 'table-cell flow object not inside a table' "$WORK/nothing.err" || grep -q 'sets no page' "$WORK/nothing.err"; then
  echo "dazzle-pdf: FAIL no page after an error (rc=$rc)"; cat "$WORK/nothing.err"; exit 1
fi
printf '(root (empty-sosofo))\n' > "$WORK/nothing.dsl"
nothing canvas nothing.json; rc=$?
if [ "$rc" -ne 0 ] || [ -s "$WORK/nothing.err" ] || ! grep -q '"pages":\[\]}' "$WORK/nothing.json"; then
  echo "dazzle-pdf: FAIL no page: the page description (rc=$rc)"; cat "$WORK/nothing.err"; exit 1
fi

# a file that cannot be written is reported, with exit code 1.
( cd "$WORK" && SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML \
    "$OUT" -t pdf -o no-such-directory/book.pdf -d book.dsl book.sgml > /dev/null 2> unwritable.err )
if [ $? -ne 1 ] || ! grep -q "no-such-directory/book.pdf" "$WORK/unwritable.err"; then
  echo "dazzle-pdf: FAIL unwritable output"; cat "$WORK/unwritable.err"; exit 1
fi

echo "dazzle-pdf: PASS"
