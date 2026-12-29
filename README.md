# dazzle

A DSSSL processor: OpenSP and OpenJade, the OpenJade Project's continuation
of James Clark's SP and Jade, ported from C++ to
[Scaly](https://scaly.io) — and, beyond the original, with a backend that
writes PDF: a DocBook book goes from its XML to a typeset PDF with one
program and no TeX in between.

DSSSL (ISO/IEC 10179) is the style and transformation language of SGML. An
engine reads an SGML or XML document, applies a stylesheet written in a Scheme
dialect, and writes the result through a backend. This repository holds the
whole chain twice:

- `packages/opensp` — the SGML parser, with the program `onsgmls`;
  `packages/dazzle` — the style engine, with the program `dazzle`, the
  original's backends and one of its own, PDF (below). Both are written in
  Scaly, a language with region-based memory management the compiler
  infers.
- `upstream/` — the C++ original they were ported from (OpenSP 1.5.2 and
  OpenJade 1.3 with a few modifications), which still builds and remains
  the reference: where the two disagree, the port is wrong.

The port follows the original name by name and algorithm by algorithm. What
it changes is what the language changes: regions in place of reference
counting, sum types and pattern matching in place of class hierarchies and
virtual dispatch.

A name may be written in any script, as the original takes it: with the SGML
declaration for XML (`upstream/pubtext/xml.dcl`) an element, an attribute,
an ID, an entity or a notation is named in Greek, Cyrillic or Han as well as
in Latin letters (`<глава id="первая">`), and a stylesheet names them the
same way -- `(element глава ...)`, `(attribute-string "ссылка")`,
`(element-with-id "первая")` -- when it is read as UTF-8
(`SP_ENCODING=utf-8`). A declaration of one's own that makes such characters
name characters, or folds them (`LCNMSTRT` and `UCNMSTRT` beyond ASCII with
`NAMECASE GENERAL YES`, `NAMECASE ENTITY YES`), is followed for every
character it names, and a stylesheet's name is then folded as the document's
are before it is compared -- so in XML, which folds nothing,
`(attribute-string "ID")` does not find `id`. A name has no character beyond
U+FFFF, here as in the original.

## Backends

SGML/XML transformation, RTF, TeX, MIF and HTML, as in the original, and the
flow object tree (`-t fot`). A `formatting-instruction` is written by the
transformation, by the TeX and by the HTML backend, as in the original, and
is nothing under the others; text in Han and kana is written by the RTF
backend as the original writes it, a character of JIS X 0208 as its two
bytes in a font of character set 128 behind its Unicode number.

The transformation has one output option the original does not have, for
what is read as HTML: `-t sgml-html`. Like the original's `-t sgml-raw` it
closes a tag where it ends and parts attributes by a blank; and a line end
that stands right behind a start tag or right before an end tag is written
as the line end it is. `-t sgml` and `-t sgml-raw` write `&#13;` there,
because an SGML parser drops a record end in those two places -- HTML does
not, and a page would have a carriage return in its text, at the head of
every paragraph a document begins on a line of its own. Nothing else
differs, and what `-t sgml` and `-t sgml-raw` write is what it was:
stylesheets written for them write the same bytes.

One backend the original does not have, in the Scaly engine only: PDF
(`-t pdf`). It sets the pages itself and writes them with the
[pdf](https://github.com/rschleitzer/pdf) package. It is rudimentary: simple
page sequences with headers and footers, paragraphs, display groups, line
fields, leaders, rules, external graphics (JPEG, PNG, SVG drawn as
paths of the page: shapes, paths, groups and their transforms, a viewBox;
and the first page of a PDF that is a drawing too, without an embedded
font or an image, as a reader shows it: cropped and turned as the file says)
and tables — enough to
set a book with the DocBook print stylesheets, and not more. Beyond that it
sets page sequences by page models (several regions, the ports that fill
them, decoration areas) and included-container-areas: areas of a fixed size
whose contents are cut off, told as too much, or go on in further areas, and
may be turned by quarter turns and scaled. What a page model generates and
what its decoration areas are made of is worked out for each page sequence,
with the node that is the current one where it is made.
Links within the document go to where the node they address begins; such a
destination is named after the element's ID where it has one, so that files set
from one document name it alike and a link from outside can say `file.pdf#id`.
The file has an outline, the bookmarks a reader shows beside the pages: every
paragraph with a `heading-level` above 0 (the characteristic of the RTF
backend, which the DocBook stylesheets set on every title) is an entry that
goes to its first line. The entries nest as the elements they were made
under do, not by their level: the DocBook stylesheets give a book's title,
its parts and its chapters all level 1.
Footnotes stand at the foot of the page: what a `page-footnote` holds -- the
extension class of the original's TeX backend, which the DocBook print
stylesheets make where they are asked for footnotes at the bottom of the
page (`bop-footnotes`) -- is set as wide as the body of the page and put at
the foot of the page it is called on, below a separator, the footnotes of a
page in the order they are called in. The text of the page ends above them,
and a page without one has no such foot. A line that calls a footnote goes
to the next page where the footnote cannot begin below it; a footnote the
page cannot hold whole is parted where one of its lines or blocks begins,
and the rest goes on at the foot of the next page, before the footnotes
called there, on as many pages as it takes. One called in a list, in the
cell of a table or in a heading that stays with its paragraph goes where
its line goes. In what a page has like every page of its kind -- a header, a
footer, the head of a table set again on the next page -- it is not called a
second time; in an included-container-area, in a port other than the
principal one and in another footnote it stands where it is called. The
separator is a rule 2 in long and 0.5 pt thick in the middle of 10 pt, or
what the first footnote of the page says with three characteristics of this
backend's (a length of 0pt: no rule):

```scheme
(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")
(declare-characteristic footnote-separator-length
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-length" 144pt)
(declare-characteristic footnote-separator-thickness
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-thickness" 0.5pt)
(declare-characteristic footnote-separator-space
  "UNREGISTERED::Dazzle//Characteristic::footnote-separator-space" 10pt)

(element footnote
  (make sequence
    (make sequence font-size: 7pt position-point-shift: 3pt
      (literal (number->string (element-number (current-node)))))
    (make page-footnote (process-children))))
```

Not here: a foot for each column of a column set (the footnotes called in
one stand across the body of the page), and floats.

What a stylesheet says stays together does. A block with `keep-with-next?:`
stands on the page of the block behind it and one with
`keep-with-previous?:` on the page of the block before it -- a heading is
not the last thing of a page, a caption not the first; of a display group
that says so it holds for its last block and its first. A paragraph, a
display group, a table or a box with `keep:` (`'page`, `#t`) goes to the
next page whole where the rest of this page does not hold it and a whole
page does; what no page holds is broken where it stands. The head of a
table stays with the first row of its body. What stays with the next
stays with as much of it as a page begins with: with the first lines of a
paragraph that `orphan-count:` keeps together, and with the first part of
a row that is set in parts -- at least one of its lines stands under it,
or it goes on to the next page with that part. What stays with the block
before it stays with as much of that as a page ends with: with the last
lines of a paragraph that `widow-count:` keeps together -- the paragraph
is parted before them like any other, and goes along whole only where it
has too few lines to be parted. And the block that brought
along what stays with it is not at the head of its page: the space before
it is the space the two have between them in the middle of a page (a
conditional space is dropped only before what stands first). Before a
group set in columns (`column-set:`) a heading stays with the first lines
of the columns: where they have no room under it, it goes to the next
page with them, and the columns begin under it there -- and what stays
with the next at the head of the columns (the letter of an index with its
first entry) goes along from column to column, each as low as the first,
and on to that page. Not here: what stays with the next as the LAST block
of such a group does not stay with the block behind the group; a block at
the head of a column that the balance made short stays there (the balance
then gives that height up); and a heading of half a page or more, or one
in a box that is open, stays where it is.

```scheme
(element title   (make paragraph keep-with-next?: #t (process-children)))
(element listing (make paragraph keep: 'page lines: 'asis (process-children)))
(element caption (make paragraph keep-with-previous?: #t (process-children)))
```

A box that is displayed (`display?: #t`) is drawn around what it holds: its
border (`box-type: 'border`, in `line-thickness:` and `color:`), its
background in `background-color:` (`'background`) or both (`'both`), from
the start indent to the end indent of the box; what stands in it stands in
by its own indents and by the spaces before and after it. A page may end
in a box: its frame is closed there and begins again on the next page, or
is open at both with `box-open-end?: #t`. A `scroll` is set as the display
group of what it holds, on pages. A rule of no length is a place and
nothing drawn.

```scheme
(element note
  (make box display?: #t box-type: 'both line-thickness: 0.5pt
    background-color: (color (color-space "ISO/IEC 10179:1996//Color-Space Family::Device RGB") 0.93 0.93 0.93)
    start-indent: 12pt end-indent: 12pt space-before: 6pt space-after: 6pt
    (make paragraph start-indent: 18pt end-indent: 18pt space-before: 4pt space-after: 4pt
      (process-children))))
```

A table that goes on to another page has its own lines there: its
`after-row-border:` under its last row of the page it leaves, its
`before-row-border:` over its head set again. A row that no page holds is
set in parts: of every cell as much as the page holds, up to a place where
one of its lines or blocks begins, the rest under the head on the next
page. Every part has the borders of the cells beside it, the first the
border before the row and the last the one after it; and where the row
leaves a page the table has its own lines as at any other break, under
the part and over the head set again. A word that is wider
than its line, with nothing before it the line could end at, is parted
where the line ends (the standard leaves that to the formatter; it ran over
the edge of its column into the next cell); what says so at the end of
that line is `word-wrap-char:`, below.

A line kept as it is and broken where it is too long (`lines: 'asis-wrap`)
says so: the line that goes on begins `asis-wrap-indent:` in from the start
indent, and the line that was broken has `asis-wrap-char:` at its end, with
room left for it -- a line that ends where the document ends it has
neither. (The original takes the indent for its TeX backend and nothing
else, and ignores the character.) With `--origins` the character is a text
of the stylesheet's, a run of no element.

```scheme
(element programlisting
  (make paragraph lines: 'asis-wrap font-family-name: "Courier"
    asis-wrap-indent: 12pt asis-wrap-char: #\\
    (process-children)))
```

A long name in running text -- a path, an option, an identifier, the name
of a parameter -- is broken where a reader takes it for broken.
`break-after-chars:` names the characters a line may end behind in a word
of the text it is said of (`"-_/.:"`): the character stays on the upper
line and nothing is put in -- a hyphen put into a name would be read as one
of its characters. It is said for a stretch of text, the names a stylesheet
sets in its typewriter face, and not for the sentences of a paragraph,
which have a full stop in "e.g." and a colon in a time of day. The
characters are taken run by run, and a run has one place: behind it
(`std::` and `vector`, `https://` and `example.org`, never between the two
colons) -- or before its last character where that is another than the one
before it, and so begins what follows (`/usr/local/` and `.config`, `key:`
and `-default`). A run has its place only between a letter or digit before
it and one behind it: `--dictionary` is not left as its two hyphens, `-t`
is whole, the point of `\.dazy` and the hyphen of `->` are no places. As
many letters or digits of the word stand before a place as
`hyphenation-remain-char-count:` says and behind it as
`hyphenation-push-char-count:` (2 each: `e.g.` stays whole), and a place is
not between two digits (`0.2.38`, `12:30`). A place with fewer letters on
a side than that is one of last resort: no line ends there while the name
has room in the next line -- a short name goes there whole --, but a line
that would otherwise end in the word by force does, where that saves the
parting (a column too narrow for `'top-to-bottom`). And in such a text the
hyphen between two letters, behind which a line may end in any other text,
is a place only as one of the characters named, under these conditions. Such a place is to the line
what the hyphen between the letters of a compound word is, a blank that
takes no room: the line
ends at the last place it holds, also where a blank stands earlier in it,
and a justified line is not widened there. A name of which a part is set
otherwise (`docbook/` and a name in italics behind it) has a place where
the two meet, and the letters before it count for the places behind; what
stands behind a place counts as far as its own text holds the word. A text
with `break-after-chars:` is not parted by the patterns of `hyphenate?:`
-- without it a name in a paragraph that is hyphenated is (`harbour-`,
`master_lighthouse`). `break-before-chars:` names characters a line may
end BEFORE, under the same conditions: those that would be read as
something else at the end of a line, the point of `book.xml` as the end of
a sentence -- `book` and `.xml`, `editor` and `.shows(name)`. The two kinds
make one run, and its place is before the first character of the second
kind in it (`first` and `...second`).

Only where no such place serves is a word parted where the line ends, and
the line says so: `word-wrap-char:` is the character at the end of a line
that ends IN a word -- at no blank, no hyphen, no place of a name --, set
as the text it ends is, with room left for it, so that a name is seen to go
on and not to end there. `#f`, the initial value: no character, as before.
It is the text's characteristic, said for the names alone or for a whole
paragraph. With `--origins` the character is a text of the stylesheet's, a
run of no element. All three are characteristics of this engine, which a
stylesheet declares; `-t pdf` and `-t canvas` set them, the other backends
take them and make nothing of them. (The standard's own way to say where a
line may end, `break-before-priority:` and `break-after-priority:`, is of
ONE character flow object and not inherited: a stylesheet would make every
character of a name itself, from a string, and the text on the page would
no longer be the document's -- and `add-char-properties` says it of a
character wherever it stands, in every sentence. The original writes the
two numbers into its FOT and for TeX and breaks no line by them.)

```scheme
(declare-characteristic break-after-chars
  "UNREGISTERED::Dazzle//Characteristic::break-after-chars" "")
(declare-characteristic break-before-chars
  "UNREGISTERED::Dazzle//Characteristic::break-before-chars" "")
(declare-characteristic word-wrap-char
  "UNREGISTERED::Dazzle//Characteristic::word-wrap-char" #f)
(element filename
  (make sequence font-family-name: "Courier"
    break-after-chars: "-_/:" break-before-chars: "." word-wrap-char: #\U-00AC
    (process-children)))
```

No line ends in a sequence that says `inhibit-line-breaks?: #t`, the
standard's characteristic: not at a blank, not behind a hyphen between
letters, not at a soft hyphen or where the patterns of a language part a
word -- an option written with its argument (`-t pdf`), a command with a
blank in it, the keys of a combination go to the next line whole. Nor at
a place `break-after-chars:` and `break-before-chars:` name, where the
sequence INHERITS them: that is the standard's sense, no line break in
the flow object. **A sequence that names the places itself keeps them** --
it says `inhibit-line-breaks?: #t` and the two characteristics, or the
characteristics are said by a sequence in it --: its blanks are held and
its long names are still broken where a name may be
(`--fonts docbook/` and `fonts/standard`), which is what a stylesheet
wants of an option with a path in it; to forbid those too, name the
characters around the sequence and not on it. A sequence WIDER THAN ITS
LINE cannot be kept so and is broken as if nothing were said, at the
blanks and the places it has, never over the edge; what is left of it
then is looked at again in the next line and stays whole where it has
room. A sequence in it that says `#f` is broken as ever. `-t pdf` and
`-t canvas` alike, and in a session a key typed before such a sequence or
into it is set from what was kept.

```scheme
(element option
  (make sequence font-family-name: "Courier"
    break-after-chars: "-_/:" inhibit-line-breaks?: #t
    (process-children)))
```

Page numbers go on behind a page sequence that began them anew
(`page-number-restart?: #t`, the characteristic of the RTF backend): the
pages before a text i, ii, iii, the text from 1 through all its chapters.
And a paragraph with `page-number-once?: #t` leaves out the number of a
page that says what the number before it in that paragraph says, with what
stands between the two: an entry of an index says a page once for two of
its terms on it, and a range that begins and ends on one page as that
page.

```scheme
(declare-characteristic page-number-once?
  "UNREGISTERED::Dazzle//Characteristic::page-number-once?" #f)
(define (entry word terms)
  (make paragraph page-number-once?: #t
    (literal word)
    (let loop ((rest terms))
      (if (node-list-empty? rest)
          (empty-sosofo)
          (sosofo-append
            (literal ", ")
            (with-mode page (process-node-list (node-list-first rest)))
            (loop (node-list-rest rest)))))))
(mode page (default (current-node-page-number-sosofo)))
```

What a simple page sequence holds is set in columns with `page-n-columns:`,
`page-column-sep:` and `page-balance-columns?:` (those of the RTF backend
too): so many columns of one width across the body of the page, the last
page's as high as each other with the third; headers, footers and footnotes
across the page. A display group in columns of its own, under a heading
that goes across them, is `column-set:` with `balance-columns?:`. Columns
that are balanced end at a height at which everything that stays together
does: a heading that stays with the next is not left at the head of the
first column with its entries in the second, a block that stays whole is
not parted for the balance -- the columns end at the next height that
keeps both together, or as they do without the balance where there is none.

```scheme
(element index
  (make simple-page-sequence
    page-n-columns: 2 page-column-sep: 18pt page-balance-columns?: #t
    (process-children)))
```

A line may end in a word where the patterns of its language part it:
`hyphenate?: #t` with `language:` (and `country:`), with
`hyphenation-remain-char-count:` and `hyphenation-push-char-count:` letters
at least before and behind the hyphen (2 each), and what the engine has for
a soft hyphen of the document -- `hyphenation-ladder-count:` and the zone,
the stretch and the next character of its own characteristics -- deciding
whether a line ends there. The engine carries no patterns. It reads them
from the directories `DAZZLE_HYPHENATION` names (separated by colons, on
Windows by semicolons, as `DAZZLE_FONTS`):
`hyph-<language>-<country>.pat.txt`, else
`hyph-<language>.pat.txt`, the names in lower case, a pattern a line in
UTF-8 -- letters with the numbers between them, a dot for an end of the
word, as TeX has them and as the text files of its `hyph-utf8` collection
are written --, and beside it `.hyp.txt` with the words that are parted
otherwise, written with their hyphens. Without such a file for the
language of a text its words stay whole, and nothing is said. The patterns
of a language are somebody's work under a licence of their own, each
language another: whoever sets a text lays the file for it there.

```scheme
(element para
  (make paragraph quadding: 'justify
    hyphenate?: #t language: 'EN country: 'US
    (process-children)))
```

```sh
DAZZLE_HYPHENATION=$HOME/hyphenation dazzle -t pdf -o book.pdf -d book.dsl book.xml
```

Not here: `lines: 'asis-truncate` (its lines are set as those of `'asis`,
over the edge, and `asis-truncate-char:` is not drawn); patterns of any
language (the suite has a handful of its own,
of no language); a word parted across two elements (the part of a word
that is set otherwise, an emphasis in it, is parted by itself, and a line
that ends between the two has `word-wrap-char:` where that is no place of
a name); places of `break-after-chars:` and `break-before-chars:` in lines
kept as they are (a listing is broken at its blanks and where the line
ends); a place between two letters (before the capital letter in
`anIdentifierLikeThis`); a name moved to the next line whole
rather than broken at its first place where that would leave the line
before it full enough (a place is taken as a blank is); the balance asked
of what is kept with a row of a table (a table in columns that are
balanced); a word
that is spelled otherwise where it is parted; a row that cells span
together with others, set in parts
(it is set whole, over the foot of the page where it is higher), and in a
row that is, the alignment of a cell, a height given for the row and the
frame of a box in a cell; `keep:` for a page where the flow is in columns
(what stays whole goes to the next column, for `'page` as for `'column`);
what stays together over more than half a page (the blocks kept with the
next go along only while they are less than that); a heading at
the head of a column said again where its block was parted -- a
stylesheet cannot ask where an area ended.
An area whose content is too much is told with the page and with where the
area is on it, so that one of several is told from the others. The exit code
of a run that sets pages is 1 after any error: one of the document, one of
the stylesheet — in its SGML or in what the expression language says of
it — and one of what the backend cannot set. (The backends of the original
keep its rule: the exit code speaks of the document alone.)
With `-t canvas` the same backend writes the pages it sets as a page
description, which a web page draws (see [In the browser](#in-the-browser)).
With `--origins` that description also says where the text of a page comes
from: for every line set, where it is, and for every piece of its text
which characters of the document it is — the element by its index among the
document's elements and the offset among that element's own characters. A
program that edits the document on the page it is set on needs both ways:
from a place on the page to the character there, and from a character to
its place. Text a stylesheet shows more than once -- a title in its heading,
in a table of contents, at the head of pages -- has a run for each showing:
a line that is set again (a header, a footer, the head of a table on the
page the table goes on to) says so, and every mark says where its element
begins among the lines, so that the showing where the document has the text
is told from the others. A mark in a line of text also says how its
element sets its text -- the size, where the baseline of that text is in the
line, slanted or bold --, by the first sequence the element's rule makes, or
as the text around it where the rule makes none: of an element that has no
character yet, an editor knows so what one typed into it would look like.
The mark of a paragraph that set nothing says it too, of the line that
paragraph would have -- the size, the baseline, slanted or bold, and how
high the line would be --, at the place its first line would begin: on
the page that line would be on, though what follows goes to the next. And
what sets nothing at the end of a page sequence is marked on the last page
of that sequence, where nothing of it is set behind it any more; at the end
of an included-container-area and of the region of a port, in that area,
under its last line. A
paragraph without content makes no page: where it ends a page sequence on
a page that is full -- or stands at the foot of one before something lower
than a line --, its mark stands there under the last line and has an
eleventh number, 1: the line it says has no room on that page, and a
character typed into the paragraph begins the next.
A line names the element its paragraph was made
for, and that is the element whose text the paragraph is: a paragraph a
rule makes for its element and fills with another element processed in a
mode (a heading, which the rule of a section makes around its title; the
first paragraph of a list item behind its bullet) names that other element,
as one made in a mode; a paragraph a rule makes and fills with what a
descendant holds (the cell of a table made by the rule of its row) is that
descendant's, and is marked as beginning there. An element that sets
nothing begins where what stands before it has got to: a paragraph without
content behind the lines of a table cell under the last of them, not at the
top of the cell. A page with footnotes at its foot says which of its lines
and marks are a footnote's, part by part, with the element each footnote was
made under, and in which line and where in it each footnote is called:
those lines stand behind the text of the page, and the document has their
text before what follows that place. And a page says which construction
rule of the stylesheet made each of its lines and marks, and of a run in a
line where an element there was set by a rule of its own: the file the rule
is written in, the line and the character in it as the Language Server
Protocol counts them — the place the engine's messages name for the rule —,
the mode the rule is of, and whether it is the rule of an element, a
`default` rule, the rule of an `id`, the `root` rule, or none: no rule
matched and the children were processed. Where a mode has no rule for a
node and goes on with those of the initial one, the mode the node was
processed in is named besides. With every rule goes the one it was come to
from — the rule of the element around, the rule that asked for the node by
`process-node-list` or `with-mode`, the rule that went on to it by
`next-match` — and so up to the root: the chain of rules that led to that
part of the page. A line says the rule that made its paragraph, or, of a
paragraph filled with an element processed in a mode, the rule taken for
that element there (a heading: the rule of the mode, come to from the rule
of the section); a mark the rule taken for its element in the initial mode,
and where none was taken — the cell made by the rule of its row — the rule
that made the paragraph. A page names its rules itself, by numbers of its
own, so that a page set again without the others is the same text when it
is the same page; and a session says behind a key and behind a change the
rules a run of the whole document says. (The engine has no `query` rules to
name.) The pages themselves are the same with and without it; the
format is described at `write_canvas` in
`packages/dazzle/*/dazzle/PdfFOTBuilder.scaly`.

A font family is looked for among the TrueType files of the system's font
directories, by the family name and style each file states, and embedded
with the glyphs the document uses; the text may be any Unicode the font has.
For a family the system lacks, its usual sans serif, serif or typewriter face
is taken instead. `DAZZLE_FONTS` names the directories to look in, separated
by colons (on Windows, where a colon belongs to a drive, by semicolons, as
the variables of the parser), in place of the system's. Where no file is
found, the text is set
in a standard font (Helvetica, Times, Courier), which has the characters of
Windows code page 1252 only.

```sh
./dazzle -t pdf -o book.pdf -d stylesheet.dsl document.xml
```

One addition to DSSSL, in both the C++ and the Scaly engine: the `directory`
flow object class. The transformation backend writes files through `entity`;
`directory` creates a directory and makes the entities inside it relative to
it, so a stylesheet can lay out a whole tree of generated files.

```scheme
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")

(make directory path: "output"
  (make entity system-id: "file.txt"
    (make formatting-instruction data: "content")))
```

A second one, in the Scaly engine only: the `file-copy` flow object class,
for a file the output needs beside it as it is -- a picture a page of HTML
shows. It has no content and two characteristics, both strings: `source:`,
the file to read, and `system-id:`, the name to write it under.

```scheme
(declare-flow-object-class file-copy
  "UNREGISTERED::Dazzle//Flow Object Class::file-copy")

(make directory path: "site"
  (make file-copy source: "fig/plan.svg" system-id: "fig/plan.svg"))
```

The transformation backend, under each of its options, reads the source
whole and writes the same bytes: nothing is recoded and no line end is
touched. A relative `source:` is taken from the directory the engine is
started in, as the PDF backend takes the file of an `external-graphic`, and
a file URL is its path. The name is joined to the directories that are open,
as an entity's is, and every directory of it that is missing is made, all
levels -- the directories of the `directory` flow objects themselves are
theirs to make, one level each. A file that lies there with exactly those
bytes is left alone, so a source that is its own destination is never opened
for writing; a file copied once in a run is not copied again, and a second
source of other bytes for a name already written in that run is told and
not written.

The copy stays below where the output goes: a `system-id:` that is empty,
absolute (it begins with a slash) or has a part `..` is refused, and nothing
is written. A path is said with slashes; a backslash is a character of a
name, and the engine makes nothing more of it on Windows. A source that
cannot be read is one message, `cannot copy file "fig/none.svg" (No such
file or directory)`, and nothing is written for it. After any of these the
run goes on and its other output is whole; it ends with the status of a run
in which an `entity`'s file cannot be opened. Nothing of a copy is written
to the output itself. Under every other backend the flow object is nothing and
says nothing: no file, no message. What it does not do: copy a directory,
or read a source by a catalog or from where the document lies.

An engine without the class takes the declaration without a word and then
refuses the two keywords, so a stylesheet that is to run with an older
engine too asks first. `external-procedure` answers `#f` for a procedure an
engine has not, and this one answers whether the engine has a flow object
class of a public identifier:

```scheme
(define class-known?
  (or (external-procedure
        "UNREGISTERED::Dazzle//Procedure::flow-object-class?")
      (lambda (id) #f)))

(define copies?
  (class-known? "UNREGISTERED::Dazzle//Flow Object Class::file-copy"))
```

The answer is the one the declaration would give under the backend of the
run: `#t` for `directory` under `-t sgml` and `#f` under `-t pdf`, where it
is an unknown class; `#f` for an identifier the engine does not know. A
class of the standard needs no declaration and is asked as
`"ISO/IEC 10179:1996//Flow Object Class::paragraph"`, the way a procedure
of the standard is named to `external-procedure`. An argument that is no
string is an error. The procedure is written with the `or` above and not
called as `(and p (p "..."))` on a name defined as the procedure: an engine
without it then says `call of non-function object "#f"` where it compiles
the call, though the answer is right.

## Performance

Measured on a code generator in daily use:
[fire](https://github.com/rschleitzer/fire), a FHIR server generated from
HL7's definitions, with all 146 resource types active. Two stylesheets read
the same 4.7 MB model. One writes a server in Scaly (309 files: the model as
data, the program, a client package, a web root), the other a server in C#
(1459 files, 260 000 lines). Both engines write the same files, byte for
byte. Apple M4 (four performance and six efficiency cores), macOS 26, fire
at `b0b8fd1`, this repository at `ce76317`; the median of three runs of
`/usr/bin/time -l`:

| stylesheet | engine | wall | CPU | instructions | memory |
|---|---|---|---|---|---|
| Scaly server | C++ | 6.17 s | 6.04 s | 101.2 G | 158 MB |
| | Scaly | 4.61 s | 4.12 s | 52.9 G | 228 MB |
| C# server | C++ | 39.96 s | 39.54 s | 316.4 G | 147 MB |
| | Scaly | 4.82 s | 3.88 s | 73.1 G | 267 MB |

The C# stylesheet is where the original takes eight times as long. Both
engines define `node-list-filter` in DSSSL (`builtins.dsl`), as a fold of
`(node-list result snl)`: a chain of pairs, which the original walks again
for every member it is asked for, so going through a filtered list is
quadratic. The port flattens such a list once, on its first access. That
stylesheet filters often, some of it inside loops over the resources.

Memory goes the other way. The original collects garbage; the port keeps
what a run allocates, in regions, until the run ends. A stylesheet that
makes much garbage costs the port more memory than the original, and an
idiom that is quadratic in garbage costs it orders of magnitude more: the
Scaly stylesheet above took 7.3 GB (the original 151 MB) until its
`string-replace` stopped copying the whole string at every match.

To run it, in a checkout of fire:

```sh
export SP_ENCODING=utf-8
dazzle -t sgml -d codegen/scaly.dsl model/fhir.xml
cp model/fhir.xml upstream/ && cd upstream && dazzle -t sgml -d codegen/map.dsl fhir.xml
```

### Building it

The two code bases are of a size: the build of the original compiles about
136 000 lines of C++, the port is about 141 000 lines of Scaly in
`packages/opensp` and `packages/dazzle`.
Building them from scratch on the same machine, the median of three runs:
CPU is the user and system time of every process of the build, memory the
largest of any one process. The C++ build is `upstream/build.sh`: OpenSP's
library, `nsgmls` and `dazzle`, compiled with `-O2 -g` through libtool. The
Scaly build is `scaly build` of the program with the opensp, dazzle and pdf
packages (Scaly 0.2.13), its package cache holding the standard library
only.

| build | wall | CPU | memory |
|---|---|---|---|
| C++, configure and `make -j10` | 53.7 s | 117.2 s | 166 MB |
| C++, `make -j10` | 21.6 s | 103.8 s | 147 MB |
| C++, `make -j1` | 61.2 s | 55.5 s | 145 MB |
| Scaly, release | 17.1 s | 15.9 s | 3.4 GB |
| Scaly, debug | 20.2 s | 19.5 s | 3.6 GB |

On one core the port builds in about a quarter of the time the original
takes, and faster than the original on ten. It needs far more memory to do
it: the compiler is one process that holds the whole program.

After a change it goes the other way:

| changed | C++, `make -j10` | Scaly, release | Scaly, debug |
|---|---|---|---|
| nothing | 0.2 s | 0.4 s | 0.4 s |
| one source file | 1.8 s | 26.4 s | 15.6 s |

(The two Scaly columns of this table are of Scaly 0.2.38 and the engine as
it is now, a module of the command line changed; the table above is of
0.2.13.) The original compiles the one file and links. The port compiles
the whole package the file belongs to, and a release build then optimizes
the whole program again. With nothing changed the tool builds nothing: it
knows what it built by the content of the sources. (The original's build is
configured without dependency tracking: after a change to a header, `make`
rebuilds nothing, and only a clean build is a correct one.)

## Install

### The programs, with nothing to build

A [release](https://github.com/rschleitzer/dazzle/releases) holds the three
programs -- `dazzle`, `onsgmls` and `dssslls`, the language server -- built
and ready to run, for six systems. One line fetches them and puts them under
one directory of yours.

macOS and Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.sh | sh
```

Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.ps1 | iex
```

| system | archive of a release |
|---|---|
| macOS 26 on Apple silicon | `dazzle-<day>-<commit>-darwin-arm64.tar.gz` |
| macOS 15 and newer on Intel | `...-darwin-x86_64.tar.gz` |
| Linux on x86-64, glibc 2.34 and newer (RHEL 9, Debian 12, Ubuntu 22.04 ...) | `...-linux-x86_64.tar.gz` |
| Linux on arm64, the same | `...-linux-aarch64.tar.gz` |
| Windows 10 and newer on x64 | `...-windows-x86_64.zip` |
| Windows 11 on arm64 | `...-windows-arm64.zip` |

The scripts take the archive of the newest release for the machine they run
on, hold it against the SHA-256 published beside it, start the engine once
to see that it runs here, and only then lay the files out:

```
~/.dazzle/bin/dazzle  onsgmls  dssslls     the programs
~/.dazzle/xml.dcl                          the SGML declaration for XML
~/.dazzle/dsssl/                           the catalog and the DTDs that read a stylesheet
~/.dazzle/LICENSE  VERSION  README.txt
```

(`%USERPROFILE%\.dazzle` on Windows.) They ask for no password and no
administrator rights and write nothing outside your home directory -- the
download itself is unpacked inside `.dazzle`. On macOS and Linux the script
says the line that puts `~/.dazzle/bin` on the `PATH` and leaves your
shell's files alone; on Windows it adds the directory to your own `PATH`,
not the machine's (`DAZZLE_NO_MODIFY_PATH=1` leaves that out too). A run
that fails leaves what was installed before as it was.

| | macOS, Linux (behind `sh -s --`) | Windows (in the environment, or a parameter of the file) |
|---|---|---|
| a release by its name, not the newest | `--version 2026-12-24-0123abc` | `$env:DAZZLE_VERSION`, `-Version` |
| another directory | `--prefix <dir>` | `$env:DAZZLE_PREFIX`, `-Prefix` |
| an archive you fetched yourself, from its directory | `--from <dir>` | `$env:DAZZLE_INSTALL_BASE`, `-From` |
| take it all away again | `--uninstall` | `$env:DAZZLE_UNINSTALL = '1'`, `-Uninstall` |
| say the options, and do nothing | `--help` | `$env:DAZZLE_HELP = '1'`, `-Help` |

`dazzle --help` in a new terminal says whether the engine is found, and
`dazzle -v` which one: its version, and nothing more where no document is
named.

```sh
curl -fsSL https://raw.githubusercontent.com/rschleitzer/dazzle/main/install.sh | sh -s -- --uninstall
```

removes the files the script laid out, the directory if nothing else is in
it, and `~/.cache/dazzle`, where the engine keeps the catalog it carries; on
Windows the entry in your `PATH` as well. With `--prefix` it leaves
`~/.cache/dazzle` alone: that is every dazzle's of yours, not the one
installation's, and the first one keeps it.

**The programs are not signed.** Nobody but this repository vouches for
them: no Apple notarisation, no certificate Windows knows. What that means
in practice:

- A file fetched by `curl` or by PowerShell carries no mark of having come
  from the network, so the programs the scripts install start without a
  question. The checksum the scripts hold the archive against lies on the
  same server as the archive: it catches a damaged download, not a forged
  release.
- An archive downloaded with a browser carries that mark, and so does
  everything unpacked from it. macOS then refuses the programs ("cannot be
  opened because the developer cannot be verified"), and Windows asks
  through SmartScreen before it starts one. Handed such an archive (`--from`,
  `-From`), the scripts take the mark off the files they unpack
  (`xattr -d com.apple.quarantine`, `Unblock-File`) -- which is you deciding
  to trust them. By hand it is the same two commands.
- Where Windows runs with Smart App Control on, it starts no unsigned
  program at all, and no script changes that: build the programs there.

A release holds more than the programs, each with its checksum, and
`SHA256SUMS` over all of it:

- `dsssl-<version>-<target>.vsix` -- the extension for Visual Studio Code
  with the language server and the engine of one system in it. The same
  packages lie at scaly.io under names that stay, and one line fetches and
  installs one (see [In an editor](#in-an-editor)).
- `dazzle-<day>-<commit>-web.tar.gz` -- the programs as WebAssembly with the
  modules that keep them in a web page, the same for every system (see
  [In the browser](#in-the-browser)).
- `dazzle-<day>-<commit>-install.pdf`, `...-user.pdf`, `...-developer.pdf`
  -- [The dazzle Book](#the-book), its three books: Installation, the User's
  Guide, the Developer's Guide, each set by the engine of that release on
  Linux, in the Liberation fonts; and the same three in German,
  `...-install.de.pdf`, `...-user.de.pdf`, `...-developer.de.pdf`.

Installation is the book on all of the above and on what comes after it:
what a release holds, the two scripts and an archive fetched by hand, what a
machine needs beside the programs -- fonts, hyphenation patterns, catalogs,
an encoding --, the language server in an editor, the archive for a web
page, a newer release, and taking dazzle away again.

### With Scaly

With Scaly installed (`curl -fsSL https://scaly.io/install.sh | sh`, on
Windows `irm https://scaly.io/install.ps1 | iex`; see
[scaly.io/download](https://scaly.io/download/)) and `git` at hand:

```sh
scaly install github.com/rschleitzer/dazzle dazzle 0.1.2     # the program dazzle
scaly install github.com/rschleitzer/dazzle opensp 0.1.0     # the program onsgmls
```

fetches the package and what it uses, builds its program and puts it beside
`scaly` on the `PATH`. This is the way for a system no archive is made for.
The language server is not published as a package yet: it comes with a
release, or out of a checkout.

## Build

Install Scaly (`curl -fsSL https://scaly.io/install.sh | sh`, on Windows
`irm https://scaly.io/install.ps1 | iex`, or see
[scaly.io/download](https://scaly.io/download/)). Then from this directory:

```sh
scaly build packages/dazzle/$(tools/version.sh dazzle)/programs/dazzle.scaly --release -o dazzle
scaly build packages/opensp/$(tools/version.sh opensp)/programs/onsgmls.scaly --release -o onsgmls
scaly build packages/dssslls/$(tools/version.sh dssslls)/programs/dssslls.scaly --release -o dssslls
```

The compiler finds dazzle's own packages in `packages/` here and the standard
library in the installation. The [pdf](https://github.com/rschleitzer/pdf)
package is fetched with git the first time, into `~/.scaly/packages/`
(`%USERPROFILE%\.scaly\packages\` on Windows) — so the first build needs git
and the network. The version the engine declares (0.2.0, in
`packages/dazzle/<version>/dazzle.scaly`) is one that is being worked on, as
the engine's own is: the tool fetches it once and keeps what it fetched --
the commit stands in `0.2.0.fetched` beside the files -- and does not bring
it up to date. A build that fails in the PDF backend with a method of
`PdfDocument` not found has an older copy than the engine needs: a checkout
of the package linked in as `packages/pdf` comes before the fetched one.

The compiler goes down into the engine's longest routines by recursion, and
how much stack that takes depends on how the compiler was built. The
compiler of Scaly 0.2.38 as it is installed builds the engine within the
8 MB a shell on macOS and Linux gives by default; with 4 MB it stops with
`scalyc: nesting too deep in ...`, names the routine and says what to do:
`ulimit -s 65520`, 64 MB, in the shell first. The scripts here say that
before they build, since it costs nothing and an unoptimized compiler takes
a multiple. On Windows the compiler brings its own stack.

A program built this way says the number of its package for its version (`dazzle -v`). The day
and the commit are stamped in by `tools/release.sh`, which builds what the
[releases](https://github.com/rschleitzer/dazzle/releases) hand out; the
`VERSION` file of a release names the pdf package too, by the git tree of
its version directory, and the commit of the Scaly repository the profiles
were trained on.

What a release holds is made by four scripts, each of which runs on a
developer's machine as it runs in the workflow (`.github/workflows/release.yml`,
started by hand): `tools/release.sh` builds the archive of the system it
runs on -- `dazzle` and `onsgmls` with a profile trained on what the Scaly
repository itself generates, `dssslls` optimised, and nothing is packed
that did not regenerate that repository's checked-in files byte for byte and
pass the engine's suites --, `tools/release-web.sh` the modules for a web
page, `tools/release-vsix.sh` the packages of the extension from the
archives, `tools/release-book.sh` the three books, in English and in
every other language the tree has a set in (`book/dazzle-book.de.xml`: the
files say the language before their ending, and a release has all three
books of a language or is not laid out). The workflow builds on six
runners, the two for Linux in a container of the oldest system promised
(AlmaLinux 9: the programs ask for no newer C library than its 2.34). The
archive for the Intel Mac is built with the profiles the leg for Apple
silicon trained (`RELEASE_PROFILES`): no LLVM 21 is to be had for that
system any more, and the compiler's code before a processor is chosen is
the same for both in all but a few functions -- those are built without
their counts, and the archive's `VERSION` says how many. The books of a
release are set on Linux, in the Liberation fonts, which have the widths of
the Times New Roman, Arial and Courier New they are set in on a Mac. The
workflow then proves each archive where nothing was built: on a second runner of
its system, with the installation script and the archive alone
(`tests/release/proof.mjs` -- the first chapter of the book command by
command, the language server as an editor starts it, the script's help as
a file and through a pipe, a second installation at another place, and
everything taken away again).

Two more scripts say what a run of the workflow builds and lay a release
out, `tools/release-plan.sh` and `tools/release-publish.sh`;
`tests/release/layout.sh` tries both without GitHub, against a stand-in
that keeps a release as a directory, and the workflow runs it first. What
is laid out is what was proved, and nothing is published unless all of it
is there -- with one way around that, for the machine that is not to be
had. GitHub gives up a job no runner took after a quarter of an hour, and
for macOS on Apple silicon that happens; the Intel Mac's leg then has no
profiles either. Such a leg fails alone, and a release gets out one of
three ways:

```sh
gh run rerun <run> --failed                    # when a runner is to be had: what was built is kept three days
gh workflow run release -f publish=true -f without="darwin-arm64 darwin-x86_64"
gh workflow run release --ref <tag> -f only="darwin-arm64 darwin-x86_64" -f publish=true
```

`without` names systems a release may go out without: it is laid out with
those that were built and proved, its notes say which it has not, and it
has no package of the extension for them. The installation script finds no
archive for such a system in it and says which release it asked;
`--version` names an older one. `only`, at the release's tag, builds and
proves the systems it names and nothing else and hands them in -- as do
the failed jobs of the first run, run again. A file that hangs on a
release that is out is never replaced: a system handed in adds its archive
and its package of the extension, and `SHA256SUMS` is written anew from
everything that hangs there, each file fetched back and held against its
checksum. (`only=darwin-x86_64` has the leg for Apple silicon run too, for
its profiles alone.)

The profile makes the programs what they are, and it is of the Scaly
repository as it was when the leg ran: the `VERSION` of an archive names
that commit. Between the releases of 2026-12-24 and 2026-12-25 the
specification there got its index terms, its pages of HTML took five times
as long to write, and that one run became three quarters of everything
counted -- so fewer paths of the engine were among the busy ones, and
`dazzle` came out an eighth smaller (on Linux 4.4 MB then, 3.9 MB now) with
more code in it, and -- measured on a Mac, the same engine built with
either profile -- no slower on any of the runs it was trained on or on the
book.

To work on the pdf package alongside, link a checkout of it in as
`packages/pdf` (git ignores the link here); the packages of this directory
come before a fetched one:

```sh
git clone https://github.com/rschleitzer/pdf ../pdf
ln -s ../../pdf/packages/pdf packages/pdf
```

The program carries its DSSSL prolog and the catalog with the DTDs that read
a stylesheet, so it runs from any directory:

```sh
./dazzle -t sgml -d stylesheet.dsl document.xml
```

(The catalog and the DTDs are laid into `~/.cache/dazzle/` the first time —
the parser reads them as files.)

On Windows the two programs take file names as that system writes them —
backslashes, a drive letter, and `;` between the entries of
`SGML_CATALOG_FILES` and `SGML_SEARCH_PATH` — on the command line and in the
environment, as the original built for Windows does; a batch file written
for `openjade` runs `dazzle` with the same lines.

### The command line

The options are the original's, and `dazzle --help` says them all, the
engine's own among them (`-d`, `-t`, `-o`, `-V`, `-G`, `-2`, `-s`, and
`--locations`, `--origins`, `--apart` of the pages). What a document and a
stylesheet mean is the original's; what a command that is wrong does is
not. The rule here: a mistake is said on the standard error output, the
status is then 1, and a command the program could not make sense of reads
and writes nothing.

- **The status is 1 after any error, with every backend** -- of the
  document, of the stylesheet, of a file a backend could not write (the
  file of an `entity`, a page of the HTML backend, a component of a MIF
  book). The
  output is still written as far as the document could be read and the
  rules stand, as the original writes it. (The original's status speaks of
  the document alone: an error in a rule, or an `entity` whose file could
  not be made, left it at 0.) A warning does not change it.
- **Refused before anything is read**: a stylesheet that is not there, is a
  directory or holds no specification (none at all, none with the ID asked
  for); no `-d`; a name behind `-t` that is the beginning of no backend, an
  empty one, an option of a backend that it does not have (`-t sgml-htm`);
  an encoding (`-b`) or a kind of warning (`-w`) the program does not know,
  an error limit (`-E`) that is no number; a `-V` that is no definition; a
  catalog named with `-c` that cannot be read; an output file that cannot be
  created; `--origins` or `--apart` without `-t canvas`, `--locations`
  without pages. The original reports most of these and goes on -- with no
  rules, with `-t fot`, without the encoding -- and ends with 0.
- **`-o` names the file of `-t sgml` and `-t xml` too** (the original does
  not look at it there); without it they write to the standard output.
- **`-f` takes every message**, those about the stylesheet with those about
  the document and what a backend says of a file it could not write, and
  writes the file anew. What the stylesheet's own errors were is said
  before the run ends for an output file that cannot be created.
- **`-v` with no document named says the version and ends** with 0; before
  a document it says the version and the run goes on.
- **`-i` and `-w` reach the stylesheet**, which is parsed with the options
  of the command line: a marked section of a stylesheet is turned on by
  `-i`. They reach a specification the stylesheet USES
  (`external-specification`) as they reach the one that is named, and so
  do the catalogs of `-c`, the directories of `-D` -- such a file is found
  beside the stylesheet wherever the program is started, then in those
  directories -- and the restriction of `-R`.
- **`-D` and `SGML_SEARCH_PATH`** name directories files are looked for in,
  the stylesheet's own document type still being found; **`-R`** lets
  nothing be read outside them, but for the catalog and the document types
  the program carries.
- **A catalog's `DOCTYPE` entry** gives its file to a document type declared
  by its name alone, in an XML document too. `DTDDECL` is read and not
  acted on.
- `onsgmls` refuses an unknown encoding, kind of warning or error limit the
  same way, and its `-v` alone ends too. `dssslls` takes `--knowledge`,
  `--study <file>`, `--help` and nothing for the server; another argument
  is said and refused.

A rule that processes its own element by its ID
(`process-element-with-id`) is refused as one that does so through a node
list is, with "node processing loop detected" and the status 1; the
original ends in a memory fault there.

Kept as the original has them: a backend's name may be shortened to its
beginning (`-t x`); a document that is not valid is processed and written,
with the status 1; the stylesheet is named with `-d` (neither the
processing instruction in a document nor a file named like it is looked
for).

The C++ reference is built in its own directory: `cd upstream && ./build.sh`.

## In the browser

Both programs run in a web page too, compiled to WebAssembly
(`wasm32-wasip1`). What they ask of the system is WASI, which the page
answers in JavaScript, with a file system in memory: the files of the page
are what the program reads, and nothing leaves the page. A
[release](https://github.com/rschleitzer/dazzle/releases) has the modules
built -- `dazzle-<day>-<commit>-web.tar.gz`: unpack it where the page is
served from and import `engine.mjs` (its README shows the lines); what
follows is how they are built and what they do.

- `web/onsgmls/` is the SGML parser. Its files are a document and its DTD
  to begin with; more are typed in or opened from the disk. It shows the
  ESIS, the messages, and the files the parser wrote (`-t out.rast`).
- `web/dazzle/` is the engine, setting pages. It runs `dazzle -t canvas`,
  and `pages.mjs` draws the description onto canvases: every character
  where the layout put it, never where the browser's own shaping would, so
  the canvas shows the page of the PDF. The first file is the document, the
  second the stylesheet. Fonts (`.ttf`, `.otf`) and images (PNG, JPEG) are
  opened from the disk; a font goes into `/fonts`, where the engine looks
  for its families (`DAZZLE_FONTS`), and the canvas draws with the same
  file. A standard font (Helvetica, Times, Courier) has no file and is drawn
  with what the browser has under that name: its glyphs may differ, their
  places do not.

A page that sets a document again at every change need not start the
program anew each time. `web/build.sh` builds the engine a second time as a
library (`engine.wasm`, from `web/engine.scaly`): `web/engine.mjs` keeps one
instance of it and calls it for every run, with the arguments of the
program, over the same files in memory:

```js
import { MemoryFiles } from './wasi.mjs';
import { Engine } from './engine.mjs';

const files = new MemoryFiles({ '/work/doc.xml': xml, '/work/doc.dsl': dsl });
const engine = new Engine(module, { cwd: '/work', files });
const { status, stderr } = await engine.run(['-t', 'canvas', '-o', 'pages.json', '-d', 'doc.dsl', 'doc.xml']);
files.text('/work/pages.json');     // the page description
files.write('/work/doc.xml', next);  // ... and the next run sets that
```

What a run allocated it has given back when it returns, so a thousand runs
take the memory of the largest one. One `Engine` may be asked for pages and
for a transformation by turns: every run binds the classes of its own
output type. Measured on an Apple M4 under node 22,
the nine pages of `tests/dazzle/pdf/book.sgml` are set in 7 ms this way, a
document of one to three pages in 3 ms.

A page that EDITS the document it sets asks more: a key is to be on the
page before the next one. `Session` of `web/engine.mjs` keeps what need not
be done again:

```js
import { Session } from './engine.mjs';

const session = new Session(module, { cwd: '/work', files });
const args = ['-t', 'canvas', '--origins', '--apart', '-o', 'pages.json', '-d', 'doc.dsl', 'doc.xml'];
let { status, head, count, changed } = await session.set(args);  // the pages, each [number, its JSON]
files.write('/work/doc.xml', next);
({ changed } = await session.set(args));           // those that are other than before
({ status, changed } = await session.type(element, from, length, text));   // a key
files.write('/work/doc.xml', split);
({ status, changed } = await session.change(args, { parent, at, was, now }));   // a paragraph split
```

- **The pages one by one** (`-t canvas --apart`, the program's too): the
  description is a line for what the pages share and a line for each page,
  and a session says of a setting only the pages that are other than it
  said them last. A reader keeps the pages it has.
- **The stylesheet is read once.** The first setting runs the engine until
  the stylesheet is loaded and keeps the bytes of its memory as they are
  then; every later one with the same arguments but the document puts
  them back and goes on from there. An interpreter that has styled a
  document is left with what it worked out for it; putting the memory back
  is what makes ANOTHER document sound, where asking the interpreter to
  forget would not be.
- **A key is set from what the engine kept.** After a setting the builder
  stays, with the flow objects the stylesheet made of the document.
  `type` says that the text of an element between two of its child
  elements is another: the texts of that run are made anew in the tree --
  where it shows, as often as it shows, with the white space a rule took
  off its ends taken off again --, the tree is laid out, and the pages
  that are other than they were are written. **Laid out is the page
  sequence the text is in, not the document**: a layout of the document
  notes what it is at the head and at the end of every page sequence that
  is in no other, and with that one sequence is set again by itself --
  twice, as a setting lays the document out: to measure, and to set the
  pages. Where it ends as it did and no element whose page is shown
  somewhere (a table of contents, an index) is on another page, the pages
  of the other sequences stand; they are neither laid out nor compared.
  Where it does not -- a chapter a page longer, a term of the index on
  the next page -- the document is laid out, as it is where it has no
  page sequences; and where the sequence is most of the document (a
  letter, a book in one page sequence) the document is laid out once, as
  it was before, which is less than its one sequence twice. No stylesheet
  is evaluated and no document parsed. What the
  stylesheet would have made otherwise of the new text -- a string it
  makes of a title, a rule that asks for the text -- is not seen: `type`
  is for the time between a key and the next `set`, which says what the
  pages are. **The first text of an element that had none is a key too**
  -- the Enter key at the end of a paragraph makes an empty one, and the
  first character typed into it (`type(element, 0, 0, text)`) goes into
  the paragraph that was made for that element, in the paragraph's
  characteristics, behind what the stylesheet put there: what the pages
  are if the stylesheet makes of the element with a text what it made of
  it without, as for every key. It answers `'whole'`, and changes
  nothing, where a run shows in pieces; in a document that is run twice
  because its pages say something only the pages decide (an indirect
  sosofo: no builder is kept for it, and a change answers `'whole'`
  too); where a run was empty and its
  element has text elsewhere (a place before a phrase the element begins
  with: where the text goes among what the paragraph holds is not known);
  and where an element without text has no paragraph of its own (the
  cell whose paragraph its row makes, the first paragraph of an item made
  behind its sign).
- **A change that is more than text is set with what the engine kept
  too.** `change` says that the document's file is written anew and what
  of it is another: the content of ONE element (`parent`, its index among
  the document's elements) -- from the element `at` on, `now` elements
  stand IN it where `was` stood; every other element is the one it was,
  in what it was in. The document is parsed again, and of it ONE element
  is processed, by the interpreter and into the builder of the setting
  before: `parent`, or the nearest element around it that stands among
  display flow objects (a paragraph, a section; not a row of a table) --
  and where that one makes nothing by itself and the rule of an element
  it is in processed it in a mode of its own, that element: a title makes
  nothing where the rule of its section sets it as the heading, and it is
  the section that is processed for it. (What makes something by itself
  is processed by itself, whoever else shows it: a section is in the
  table of contents by the rule of its book, and is not the book.)
  Its rule finds what it found when the element was processed last --
  the style stack, the flow objects open, as they were then, kept --, and
  what it makes goes where what it made stood; no rule of an element
  around it is evaluated. In it, an element that did not change and that
  what changed is not in is not processed either: the flow objects it
  made are taken out of the old tree. (An element is taken where it
  stands among display flow objects, not in a table, and not if content
  it put aside for a port came back outside it.) So what the stylesheet
  makes of an element by its neighbours, what elements ELSEWHERE make of
  the changed one, and what those around it make of it beyond the nearest
  that shows it, is as it was -- the number of a note behind one that
  came in, a reference to a heading, a table of contents --, and
  `change`, as `type`, is for
  the time until the next `set`. Where nothing was kept for an element
  around the change, the document is processed from its root, with every
  rule on the way down. `resumed` of the answer says which it was.
  **A page that is the same but for the indexes of its elements is not
  said**: where elements came or went, every element behind them has
  another index, on every page behind -- and whoever holds a page knows
  by how much. `shift` of the answer says it again (`{ at, was, now }`,
  null where none came or went), `shift_page` of `web/engine.mjs` moves a
  page that was read, and `pages` of the session are moved when asked
  for.
  The page sequence the change was processed into is laid out by itself,
  as for a key. It answers `'whole'` where it cannot be done. Every
  changed document read stays in the memory until a setting of the whole
  document gives it back -- and **the session makes that setting itself**
  where the changes have left half a gigabyte, or what room could be
  reserved, or where a change found no memory and ended the instance: in
  the place of the change, answered as a change (`whole` of the answer),
  with the pages that are other than those held. A hand that does not
  rest is answered every time, one change in so many slower than the
  others, in a memory that does not grow. The
  document type does not stay -- where the declaration is, character for
  character, the one the run before read, that run's document type is
  taken and the declaration not read (`declared` of the answer says
  whether it was): DocBook's is 40 MB and 45 ms of every such run, and
  most of both where the document is small. And what the changes leave
  has room of its own, reserved with what a setting takes (`room` of the
  constructor, less where the memory cannot be had): the memory does not
  grow by them, and the setting that follows gives all of it back by
  putting the bytes back, as every setting does -- no new instance, the
  stylesheet not read again. `left_behind()` says how much it is, for a
  host that would rather set when the hand rests than at the change that
  finds the room used up. In a page that cannot have the room, half of it
  is asked for, a quarter, none; and where not even what a setting takes
  can be had in advance, the setting makes the memory grow as far as it
  needs and the next one begins in a new instance.
- **What an answer cost is counted**: `laid` of it is how many pages the
  layout set -- those of a chapter, twice, for a key in it; three and
  four times the document's for a setting of a book with an index in
  balanced columns (the heights the balance tries are tried in the page
  sequence of the index, not in a layout of the document each).

Measured as above on the DSSSL standard, a DocBook book of 314 pages with
the print stylesheets of 1.79: a run of the program's kind 960 ms, a
setting in a session 750 ms, a key 42 ms where the lines stay on their
pages and 155 ms where a line more moves 250 of them. A book of 154 pages:
590, 430. A phrase marked or a paragraph gone in the standard: 170 to
190 ms, one page said or seven; a paragraph split that moves a line onto
the next page, and with it a hundred pages: 200 ms; a section come in:
300 ms, every page behind it another -- each 45 ms less since the
document type is not read again (a phrase marked, a paragraph split or
a section come in where few pages move: 115 ms in the standard, 50 in
the book of 154 pages). The pages are those of a whole
setting -- but, for the section that came in, the table of contents and
the number of the section behind it. (Those were measured while every key
laid the document out.) With the stylesheets for DocBook this book is set
with, where every chapter is a page sequence and the index stands in
balanced columns: this book, 552 pages -- a setting in a session 1.8 s
(2.3 s while every height of the balance was a layout of the document),
a character typed into a paragraph of its middle 5 ms (620), the Enter
key and two paragraphs made one 90 ms (720), most of it the document
read; 1500 characters typed one behind the other, six of them laid the
document out, 310 ms each. A book of 262 pages: 0.8 s, 6 ms (355),
54 ms (404). `tests/dazzle/session.sh` holds the pages apart
against the page descriptions of the PDF suite, and against a run of the
whole document after each: 150 keys drawn by chance, and 114 changes that
are more than text -- paragraphs split and made one, notes and paragraphs
come and gone, phrases marked in a paragraph and in a cell, marks taken
off, in parts of the document and in parts of parts --, each with a key
behind it; and some 120 keys and changes in a document with footnotes at the
foot of its pages -- keys in a footnote and in what calls one, words put in
and taken out before them so that a footnote goes to the next page with
its line, footnotes come and gone, the paragraph that calls one split, a
phrase marked in one. `tests/dazzle/long.sh` holds, with the stylesheets
for DocBook, what a key costs in a book of 125 pages by the pages laid
out -- 8 for a character and for a paragraph split, where a setting lays
out 380 --, and the memory over 300 changes with room for a few, each
answered, also in a module that cannot have more memory than a setting
takes and a little. Not here: a page sequence that ends otherwise than it
did is not followed by setting only what is behind it -- the document is
laid out, and so is one without page sequences, or with all of it in one;
the changed document is read whole -- most of what such a change still
takes; a changed
document read stays in the memory until the next setting of the whole
document, 2 KB an element and 22 bytes a character with DocBook's
document type (40 MB for the
standard, 20 for the book of 154 pages, 58 for the book of 262 and 110
for this one: half a dozen changes of the one and four of the other fill
the room, and the next is a setting, 0.8 and 1.8 s -- giving a document
read back without one needs an interpreter that forgets it), and what is
kept of the elements for `change` is 60 MB of a
setting of it; the session keeps the memory of the largest setting, the
room for the changes -- reserved, and used as far as they get -- and the
bytes of the stylesheet loaded beside it (80 MB for 1.79).

Building a page takes a [wasi-sdk](https://github.com/WebAssembly/wasi-sdk)
(`WASI_SDK`, else the last `~/opt/wasi-sdk-*`), whose clang compiles the
C the programs use. Then, from this directory:

```sh
web/onsgmls/build.sh && python3 -m http.server -d web/onsgmls
web/dazzle/build.sh  && python3 -m http.server -d web/dazzle
```

and open `http://localhost:8000/`. The script builds the program into the
page's directory and copies the WASI host (`wasi.mjs`) beside it from the
standard library of the Scaly installation. The page must come over HTTP: a
browser loads no module from a `file:` URL. `web/build.sh onsgmls|dazzle
out-dir` builds into another directory; the stack is as for the programs
(above).

## In an editor

`dssslls` is a language server for DSSSL stylesheets, a program of this
repository like the other two, written in Scaly, with an extension for
Visual Studio Code that starts it ([`editors/vscode`](editors/vscode)). Any
editor that speaks the Language Server Protocol can start it the same way: it
reads and writes its standard input and output.

```sh
scaly build packages/dssslls/$(tools/version.sh dssslls)/programs/dssslls.scaly --release -o dssslls
```

Neither needs building to be used. The extension is a package for each of
the six systems, with that system's `dssslls` and `dazzle` in it, and it is
installed from scaly.io, where the packages of the newest release lie under
names that stay:

```sh
curl -fLO https://scaly.io/downloads/dsssl-vscode-<target>.vsix && code --install-extension dsssl-vscode-<target>.vsix
```

```powershell
iwr https://scaly.io/downloads/dsssl-vscode-<target>.vsix -OutFile dsssl-vscode-<target>.vsix; code --install-extension dsssl-vscode-<target>.vsix
```

The target is `darwin-arm64`, `darwin-x64`, `linux-x64`, `linux-arm64`,
`win32-x64` or `win32-arm64`; `dsssl-vscode.vsix`, without one, has no
program in it and starts the `dssslls` and the `dazzle` of the search path.
`https://scaly.io/downloads/dsssl-vscode.txt` names the release the packages
are of, and <https://scaly.io/dazzle/vscode/> says all of it system by
system. The same files hang on every
[release](https://github.com/rschleitzer/dazzle/releases) as
`dsssl-<version>-<target>.vsix`. The extension is not in the editor's
Marketplace, so nothing brings a newer one by itself: the same line, run
again, does.

The extension starts the programs it brought along unless the settings name
others, and reads the `xml.dcl` it brought before an XML document where the
folder has none. (One package for each system, not one that fetches its
program when it is first used: an extension that works without the network
and runs nothing it did not come with.) For another editor the server is in
the archive of the programs.

On Windows the server takes file names as that system writes them: a drive
in a uri in either spelling (`file:///c%3A/work/book.dsl`,
`file:///C:/work/book.dsl` -- one file), a server before the path
(`file://server/share/book.dsl`), backslashes in the settings; and it
starts the engine through `cmd.exe`. A text with line ends of two
characters has its problems at the same places and is indented by the same
edits as with one.

What it knows of the language it does not carry as a table of its own: the
engine is linked into it, and when it starts it asks the engine's interpreter
for its forms, its procedures with the number of their arguments, the flow
object classes and which characteristic each takes, the inherited
characteristics with their initial values, the units, the symbols and the
named characters (`dssslls --knowledge` prints all of it as JSON). A
procedure added to the engine is known to the server built from the same
tree. The lines that say in a few words what a name is for are the server's
own. And one more thing is: a characteristic the engine keeps and hands to
no backend it notes as one the engine makes nothing of -- unless a backend
reads it where it is kept, as `-t pdf` reads `asis-wrap-char:`. Which
backend does that the engine's table does not say, so `tests/lsp/knowledge.mjs`
asks the engine: each such characteristic set and not set under each
backend, and what is written must differ exactly where the server says a
backend sets it (`"set-under"` in `--knowledge`, `"ignored"` where none
does).

It asks for what is beyond the standard as well. The procedures the engine's
prolog makes out of others (`char-ci=?`, `string-ci<?` and their like) are
read from the prolog. A second interpreter, made with the option `-2`, says
what only that option has: thirteen procedures, the unit `pc`, and every
keyword that ends in a question mark written without it. And the extensions
a declaration names by a public identifier -- eleven flow object classes,
thirty-eight characteristics, eight procedures -- are asked of that
interpreter under each backend in turn, as a stylesheet would declare them:
under which backend the engine binds one, a class with the keywords it takes
and whether it takes content, a characteristic with the kind of its value, a
procedure with its arguments. `--knowledge` has them under `extensions`:
`flow-object-classes`, `characteristics` and `procedures`, each entry with
its `id` and its `backends`, and `units-option2`. The identifiers themselves
are the one thing the engine says as a list (`Extensions`), because it binds
them by comparing; the test reads the engine's source for every identifier
it compares, and one that is bound and not listed fails.

A stylesheet is read as the engine reads it -- the SGML around the
expressions with its declarations of entities, its marked sections and
comments, several `style-specification`s in one document, the files an entity
takes in, the specifications of other documents named by `use`, catalogs --
but tolerantly: a file that is half typed is still read. A file that is only
a piece of a stylesheet is judged in the specification it belongs to, which
is looked for among the stylesheets beside and above it, or named in the
settings.

- **Problems, as one types**: a parenthesis that is never closed, said at the
  one that opens, and one too many; a string left open; a name nothing
  defines; too few or too many arguments, for the engine's procedures and for
  the stylesheet's own; a flow object class the engine has not; a keyword
  that is no characteristic of the class, and one the engine reads and does
  nothing with; a symbol the engine does not know as a value; a mode nothing
  defines; an entity nothing declares, a file that is not there, a `use` that
  names no specification; a name defined twice in one specification (the
  engine's error), and one a using specification defines itself (a hint: the
  engine takes that one); content in a `make` of a class that takes none; a
  keyword argument a procedure of the stylesheet has not; a definition
  inside a body; a first word that is no
  form at the top of a specification; a form, a procedure, a unit or a
  keyword without its question mark that only the option `-2` has; two
  rules of one pattern; a definition nothing uses (a hint); a rule for an
  element the document type has not, when a document is configured. What the
  engine says while it loads a stylesheet is an error; what it would say only
  when a definition is used is a warning.
- **The traps**, each of which the engine answers late, elsewhere or not at
  all: a definition with the name of a flow object class, which hides the
  class (`hides-class`, and `hidden-class` at every `make` the engine then
  refuses); `inherited-...` and `actual-...` asked outside the value of a
  characteristic (`reader-outside`), and a characteristic that is not
  inherited in a `style` (`style-not-inherited`); `(children
  (current-node))` in the rule of the root, which is the empty node list
  (`root-children`); a number with a unit the engine has not, as `1pi`
  (`unknown-unit`).
- **What the SGML parser makes of a file before the expressions are read**:
  a tag, a comment, a processing instruction, the end of a marked section or
  a reference to an entity in a string (`markup-in-string`) or behind a
  semicolon (`markup-in-comment`) -- a comment that happens to end swallows
  what lies between without a word --, the same in the middle of a name, as
  the processing instruction `char<?` begins (`markup-in-code`), two hyphens
  inside an SGML comment
  (`comment-dashes`), a character beyond ASCII, which the parser refuses or
  reads otherwise unless the engine is told the encoding (`non-ascii`). A
  marked section of character data in a string or a comment is what it is
  meant to be, and a file without a document type declaration that nothing
  takes in is not read as SGML: nothing of this is said there.
- **Extensions**: in a `declare-flow-object-class`, a
  `declare-characteristic` and an `external-procedure` the public identifiers
  the engine binds are offered, each as the whole text of the string; a
  hover on one, or on the name declared with it, says under which backend
  the engine binds it and as what; a `make` of a declared class is offered
  and held to the keywords that class takes; a call of a procedure bound by
  `external-procedure` is counted; an identifier the engine binds under no
  backend is noted (`unknown-extension`).
- **The engine's own verdict**: on saving, or by command, the engine is run
  on the configured document and its messages stand at their places; two
  more commands write the PDF and the flow object tree beside the main file.
- **Completion**: after `make` the classes, in a `make` the characteristics
  of that class and the inherited ones, behind a characteristic its symbols;
  after `with-mode` the modes; the stylesheet's own definitions from every
  file of the specification, with the names bound in the expression around;
  the engine's procedures; the forms where a form can stand, with rules and
  definitions to fill in; units behind a number, named characters behind
  `#\`, entities behind `&`; the element and attribute names of the document
  type; in a `define-language` the words a language is said with.
- **Hover and the arguments of a call**: how a definition is written, the
  comment above it and where it stands; for a name of the engine what it is,
  its arguments, its initial value.
- **Definitions, references, renaming** across the files of a specification;
  the rules written for an element; who calls a procedure and whom it calls;
  a renaming is refused where it would change what a name means -- a name of
  the engine, one the specification has already, one that an expression
  using it binds itself.
- **The outline** of a file and the definitions of all files by name;
  folding; the expressions around a place, each inside the next; names
  coloured by what they are.
- **Indentation** as Lisp is indented, for a file, a range, and the line
  just begun. Only the white space a line begins with is ever changed, and
  not that of a line that begins inside a string or inside markup. An empty
  line is left empty -- but for the one the Enter key has just begun, which
  is given the room of what will be written in it.
- **Fixes**: define the missing name, remove the definition nothing uses,
  take away the parenthesis too many, bind an inner definition with `let`;
  write the character that begins markup in a string, or the characters of
  a string beyond ASCII, by their numbers (`\U-003C;`); ask for the element
  of the document in the rule of the root; write `pica` for `pi`; give a
  keyword its question mark.

Not here: the types of values -- that a procedure is given a string where it
wants a number the engine says when it runs; the qualifiers of a pattern are
not checked; the symbols
offered behind a characteristic are the usual ones, a suggestion, for the
engine takes any symbol it knows there and judges it when it sets; which
characteristic a backend ignores is known only where the engine itself
marks it so; the document type is read for its names only, without what a
marked section leaves out; a renaming does not look into strings. The server
does not know which backend a stylesheet is written for: what an extension
is under one backend and is not under another it says in words, and a
keyword a declared class does not take is a warning. That `string-ci=?` and
its like need a language declared the engine says when it runs.

`tests/lsp/run.sh` speaks the protocol to the server as an editor does:
what it knows against the engine (every class with every keyword, 2990
pairs, which class takes content, every first word of a form at the top
of a specification, and of the extensions every class with every keyword
and every characteristic under every backend, the arguments of the
procedures, the units, what the option `-2` adds), each
feature on a specification of three files, a hand that types -- characters
put in and taken out at places drawn by chance, every question asked in
between, the server still there --, and no error where the engine has
none -- on the 373 stylesheets of the book's examples, held against what the
engine said of each, and on the DocBook print stylesheets where they lie
beside the book (109 files, 1.6 MB: read and judged in 17 ms, and a key in
the largest file answered with that file's problems in 12 ms, measured on
an Apple M1 Pro). Two more hold what another system would show first: the
file names of Windows and line ends of two characters (`names.mjs` -- on
Windows with that system's own names and the engine started through
`cmd.exe`, elsewhere with the parser's switch `SP_FILENAMES=msdos` over a
directory called `c:`), and which programs the extension's entry starts
and which declaration for XML it names (`extension.mjs`, the editor stood
in for). `tests/lsp/vscode.sh` runs the
extension in a Visual Studio Code named to it.

### In a page

The server runs in a web page too, for an editor that is one:

```sh
web/build.sh dssslls <dir>
```

builds it as a library for `wasm32-wasip1` -- `dssslls.wasm`, with
`dssslls.mjs` and the two files of the WASI host (`library.mjs`,
`wasi.mjs`). There is no second protocol: `Server` of `dssslls.mjs` keeps
one instance of the module and gives it the messages of the Language Server
Protocol one by one, as an editor writes them to the program's standard
input, and answers what the server wrote for each -- its response, and what
it says of itself, the problems of a file among them. The files it reads
are those the page gives it (`MemoryFiles`); a page keeps it in a worker.

```js
import { MemoryFiles } from './wasi.mjs';
import { Server } from './dssslls.mjs';

const server = new Server(await WebAssembly.compileStreaming(fetch('dssslls.wasm')),
  { files: new MemoryFiles({ '/work/book.dsl': bytes }), cwd: '/work' });
server.said = message => { /* textDocument/publishDiagnostics, ... */ };
await server.start('file:///work', { lexical: true });
await server.open('file:///work/book.dsl', text);
const tokens = await server.request('textDocument/semanticTokens/full',
  { textDocument: { uri: 'file:///work/book.dsl' } });
```

- **What a process does is not there, and the server says so**: a page has
  no engine to start. The server a page keeps names no command among its
  capabilities, judges nothing on saving, and refuses a command it is asked
  for all the same with the reason; the page sets the document itself, with
  the engine it has, and puts the engine's messages where it shows the
  server's.
- **An instance that ended is made anew** by the next message, and told
  again what the one before it was told: how it was begun, its settings,
  and every text that is open as it stands.
- **For an editor without a grammar of its own**: with `lexical` (an option
  at the beginning, or a setting; the program takes it too) the tokens by
  meaning say the strings, the numbers, the comments and the markup around
  the expressions as well, a token a line -- what Visual Studio Code has a
  grammar for, and a page that draws its own text has not.
- **Two questions of its own**, of the program as of the module:
  `dsssl/files` (`textDocument`) answers the files of the specification a
  file belongs to, the main file first; `dsssl/rules` (`textDocument`,
  `name`) the places of the rules written for an element of that name, in
  every file of the specification.

The module is 2.8 MB. Under node an instance is made and begun in 11 ms;
the DocBook print stylesheets are read and judged in 33 ms, and a key in
their largest file is answered with that file's problems in 12 ms -- half
again to twice what the program takes. `tests/lsp/wasm.sh` asks the module
what `tests/lsp/run.sh` asks the program: every feature, the hand that
types, the 373 stylesheets against the engine's verdicts.

Not here, in a page: the engine's own verdict, and the PDF and the flow
object tree written by command -- a page's engine is the page's to ask.

## Test

```sh
tests/run.sh
```

builds both programs once and runs every suite: the engine's suites compare
its output, backend by backend, with files the C++ reference produced (the
PDF backend's with files of its own, looked at when they were frozen); the
SGML corpus (386 documents) compares the parser's ESIS output, its messages
and its status with the reference's; `tests/opensp` runs the parser's unit
tests. An expected result is recorded from the reference's program: the
scripts that record refuse the port's own (`tests/sgml/recorded`). And
what a script wrote -- the tables of messages, the names of characters, the
files the program carries -- is made again and compared
(`tests/generated.sh`), as is what `tools/next-version.sh` does to a copy of
the packages (`tests/release/versions.sh`).

With a wasi-sdk and node it runs the corpus and the engine's suites again
against the programs built for the page, under the page's WASI host
(`tests/sgml/wasm.sh`, `tests/dazzle/wasm.sh`): the same goldens as the
native programs; and the language server's suites against the server built
for a page (`tests/lsp/wasm.sh`). `tests/dazzle/resident.sh` sets the documents of the PDF
suite a hundred times each in one instance of the engine and holds the
memory to what the first rounds took -- to the byte where the runtime is
told to keep nothing of what a run released, and to what it may keep (2 MB)
in an instance that runs as a page does; `tests/dazzle/session.sh` holds a
document that is edited -- its pages apart, the stylesheet read once, a
key set from what the engine kept -- against runs of the whole document,
and the memory over some hundred changes beside a document type of two
thousand declarations: the document type taken and not read, the memory
what it was after the first settings, no stylesheet read for the settings
the session makes; and without room for what the changes leave, never
more than a setting, what they may leave and one change, with as much
reserved for a setting at the end as at the beginning;
`tests/dazzle/long.sh` holds the work of a key in a book -- the pages of
its chapter laid out, not the book's -- and hundreds of changes each
answered in a memory that does not grow, and the Enter key at the end
of a paragraph with the keys typed into the paragraph it made, none of
them answered `'whole'`. With Chrome as well, it drives both pages in headless
Chrome as a reader does (`tests/sgml/page.sh`, `tests/dazzle/page.sh`). A
suite whose tool is missing is skipped by name.

## The book

`book/` is The dazzle Book, a first draft, written in DocBook 5.2: one
document, `dazzle-book.xml`, a set of three books, and a file for each
chapter -- and beside it the same set in German, `dazzle-book.de.xml`.

**Installation** gets dazzle onto a machine and keeps it working there:
what there is to install and what a release holds; the two installation
scripts with what they can be asked for, an archive fetched by hand,
programs that nobody signed, the Scaly tools; what the programs find on a
machine and what they are told -- the catalog the engine keeps for itself,
fonts, hyphenation patterns, catalogs, encodings --; the language server in
an editor; the archive for a web page; a newer release, a second
installation, and taking dazzle away again.

The **User's Guide** has four parts and its appendices.
The first is a tutorial that assumes no Scheme -- a first run,
expressions, names and procedures, decisions, lists and recursion,
quantities, the document as a tree, construction rules, characteristics and
inheritance, sosofos as values, modes, a complete stylesheet, a first
transformation that writes SQL and a C header --, each chapter with
exercises and their solutions. The second is typesetting with the engine as
it is: groves, the processing model, the flow object classes the PDF
backend sets, paragraphs and line breaking, page sequences, fonts, tables,
numbering and cross references, graphics, organising a stylesheet, and the
page description -- with small stylesheets of its own, not with those of
DocBook. The third is transformation and code generation. It begins with a
tutorial of its own, three chapters that build a code generator in steps
that are each run: what is to be generated written by hand first, with two
instances that differ, as the reference; the model read off it and its
metamodel, a document type, a declaration at a time; the generator from a
stylesheet that does nothing to the files of the reference pasted in as
templates and cut open where something varies, generated and compared after
every cut; and the first extensions of the model, a relationship between
two records among them, with the mistakes they bring. Then: the backend that
writes text, files and directories, models in XML with a document type and
a stylesheet that checks them, a generator that writes TypeScript and SQL
from one model -- names converted with a declared language, values escaped
for each target, the generator in several specifications, tested against
approved files and measured on large models --, and the cases in which
DSSSL is the wrong tool for it. The fourth is the reference: the command
line with the parser's catalogs and the environment, stylesheets as SGML
documents, the backends one by one, the engine against the standard clause
by clause, what it has beyond the standard, writing stylesheets with the
language server in an editor, and the engine in a web page. The appendices
list the forms, the procedures, the flow object classes and the
characteristics, of the standard and of the extensions with the backends
that bind each -- made by a script from what the engine itself says of its
language (`dssslls --knowledge`), not written by hand --, the messages one
meets with what each means, and where the programs come from.


The **Developer's Guide** says how dazzle is made, for whoever changes it:
what it is made of, building and testing it, and what a port from C++ keeps;
the parser and the grove; the expression language read, compiled and run,
its values and their memory, a specification loaded, and the processing of
a document; the flow object tree and its backends, the layout that sets
lines and pages, the page description, the engine that keeps, and the
command line; the programs for a web page and the language server; a
release, these books, and how a change is made. Each chapter says what its
piece is for, how its parts work together, and what must hold in it, rule
by rule, each with the test that holds it.

Each book has a title page, footnotes at the foot of the page, its pages
counted i, ii before the text and from 1 through the chapters, and an index
of its own in two columns -- that of the User's Guide of some two thousand
terms: every name of the language and every option where a section speaks
of it, and the terms the chapters introduce, a page named once for each. A
reference from one book into another says the book.

Every command the books show lies under `book/examples/` with what the
engine gave, and `book/examples/run.sh` runs them all again and compares
(`DAZZLE=<engine>`; the SGML declaration for XML is taken from
`upstream/pubtext/xml.dcl`; `DSSSLLS=<language server>` and
`DAZZLE_WEB=<directory of the programs built for a page>` for the examples
that need them -- a directory of examples says in a file `needs` what it
needs beyond the engine, and is skipped by name where that is not there).
The chapters of Installation and of the User's Guide, and the chapter of
the Developer's Guide on these books, are made from `book/src/` by
`book/tools/build.py`, which takes every listing from those files -- a
listing is changed there, not in `book/chapters/` -- and the tables of the
reference appendices from what `dssslls --knowledge` wrote
(`book/tools/reference.py`, with a line of description for each name in
`book/src/lines.txt`), lays the index terms into the text
(`book/tools/index.py`, with what a section is about in
`book/src/index.txt`; each book has its index, and the script measures each
by itself), and numbers the lines of a listing that a message shown beside
it names a line of. The other chapters of the Developer's Guide are written
in `book/chapters/`, with their index terms in them, and what they mark up
as a file, a function or a variable of this repository is held against the
tree by `book/tools/names.py`. `python3 book/tools/build.py --check` writes
nothing and says a chapter that is not what its template gives, and then
runs the checks beside it: the indexes, a line for every name of the
language, the names, and `book/tools/languages.py`, which holds the German
set (`dazzle-book.de.xml`, with its chapters under `chapters/de/` and their
templates under `src/de/`) to the English one chapter by chapter and ID by
ID: the same books, the same chapters, the same listings, run once. What it
cannot hold is the prose, so a change to an English chapter is made in the
German chapter of the same name too.

The books are set by the engine, from the repository alone, by one script:

```sh
DAZZLE=<engine> book/tools/set.sh pdf <directory>     # dazzle-install.pdf, dazzle-user.pdf, dazzle-developer.pdf
DAZZLE=<engine> book/tools/set.sh html <directory>    # the pages of all three, flat: index.html, book-user.html, first-run.html ...
```

A page of HTML is named after the `xml:id` of its element, so a chapter
keeps its address when it moves, and the search of every page is over all
three books; `SET_PDFS=<where>` makes the first page and the page of each
book lead to the PDFs, `SET_PDF_PREFIX` says what their names begin with
where they are not `dazzle-`, `SET_PDF_SUFFIX` what stands before their
ending (`.de` for the German files of a release), `SET_FONTS=<pattern>`
fails a run whose PDFs are not set in the fonts asked for, and a third
argument names another language (`de`: into `<directory>/de/`, under the
same names). At its head a page leads to the same page in the other
language, where that language has it (`SET_ALTERNATES=no`: no page does).
The script writes nothing into the
tree: it sets a copy. By hand, one book of the set is

```sh
cd book
SP_ENCODING=utf-8 dazzle -t pdf -o dazzle-user.pdf -V '(define %set-book% "book-user")' -d style/dazzle-book.dsl docbook/xml.dcl dazzle-book.xml
```

and without the definition the set as one file, book behind book.

`book/docbook/` is what they are read and set with: a document type for
DocBook 5.2.1 (`dazy.dtd`), the SGML declaration for XML, a catalogue, and
DSSSL stylesheets for DocBook written for dazzle (`dsssl/`, with a README
that lists their parameters). It is a COPY of the outfit for DocBook of
[dazy](https://github.com/rschleitzer/dazy), written by that repository's
`docbook/outfit.py`; `book/docbook/dazy.outfit` is its stamp -- the version
of the outfit, the day, and the SHA-256 of every file. No file of the copy
is changed here: what the books want otherwise stands in two stylesheets of
their own over the copy, `book/style/dazzle-book.dsl` for the printed pages
and `book/style/dazzle-book-html.dsl` for those of HTML (in a directory of
their own: the parser reads a file named `catalog` beside every file it
reads, and an SGML declaration named there would be the stylesheet's too --
beside the document is where such a catalogue comes to lie). A
newer outfit is taken by running the script again, from a checkout of dazy:
`python3 docbook/outfit.py <dazzle>/book/docbook` writes it in the place of
an unchanged copy, says what changed, and leaves a changed copy as it is
(`OUTFIT=<that script> book/tools/set.sh ...` sets the books with a newer
outfit before it is taken).
The copy is dazy's and under dazy's licence, the MIT License, © 2026 Ralf
Schleitzer: [`book/docbook/LICENSE`](book/docbook/LICENSE) is its text, a
file of the copy; `dazy.dtd` was written on
from the DTD of DocBook 5.0 and is held against the schema of DocBook 5.2.1,
and has the copyright and permission notice of the DocBook schema at its
head, which asks for exactly that and for a changed schema to be named a
variant, as this one is; `xml.dcl` is the SGML declaration for XML of the
Web SGML annex to ISO 8879, with the changes for validating that it names.

## License

The license of the original, see [`LICENSE`](LICENSE): © 1994–1998 James
Clark, © 1999, 2002 the OpenJade Project, © 2026 Ralf Schleitzer for the port
and the modifications.
