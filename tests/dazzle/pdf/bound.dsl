<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; inhibit-line-breaks?: #t on a sequence: no line ends in it. An option
;; written with its argument, a command with a blank in it, the keys of a
;; combination are one thing to a reader -- the same paragraph with
;; nothing said, where a line ends at the blank of the option, and with
;; the characteristic, where the option goes to the next line whole;
;; justified; a hyphen between letters, a soft hyphen and a place the
;; patterns of a language find, none of them a place in such a sequence;
;; the places break-after-chars: names, which are none where the sequence
;; inherits them and stay where it names them itself, its blanks held all
;; the same; a sequence wider than its line, broken as if nothing were
;; said, and what is left of it whole in the next line; in the narrow
;; cells of a table; a sequence in one that says it; and one in it that
;; says #f.
(declare-characteristic break-after-chars
  "UNREGISTERED::Dazzle//Characteristic::break-after-chars" "")
(declare-characteristic word-wrap-char
  "UNREGISTERED::Dazzle//Characteristic::word-wrap-char" #f)
(define (attr name) (attribute-string name))
(element doc
  (make simple-page-sequence
    page-width: 110mm page-height: 200mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    (process-children)))
(element h (make paragraph font-weight: 'bold font-size: 8pt space-before: 8pt keep-with-next?: #t (process-children)))
(element p
  (make paragraph
    end-indent: (if (attr "narrow") 50mm 20mm)
    quadding: (if (attr "justify") 'justify 'start)
    hyphenate?: (if (attr "parted") #t #f)
    language: 'ZZ
    (process-children)))
;; a name with nothing said of it, and one in which no line ends
(element free (make sequence font-family-name: "Courier" (process-children)))
(element held (make sequence font-family-name: "Courier" inhibit-line-breaks?: #t (process-children)))
;; text of the paragraph's own face in which no line ends
(element one (make sequence inhibit-line-breaks?: #t (process-children)))
;; the places of a name: said around a sequence that holds, by the one
;; that holds, and in it
(element names (make sequence font-family-name: "Courier" break-after-chars: "-_/:" word-wrap-char: #\U-00AC (process-children)))
(element both (make sequence font-family-name: "Courier" break-after-chars: "-_/:" word-wrap-char: #\U-00AC
  inhibit-line-breaks?: #t (process-children)))
;; in a sequence that holds, one that does not
(element loose (make sequence inhibit-line-breaks?: #f (process-children)))
(element em (make sequence font-posture: 'italic (process-children)))
(element tab (make table
  (make table-column column-number: 1 width: 30mm)
  (make table-column column-number: 2 width: 30mm)
  (make table-column column-number: 3 width: 30mm)
  (make table-part (process-children))))
(element row (make table-row (process-children)))
(element c (make table-cell cell-before-row-border: #t cell-after-row-border: #t
  cell-before-column-border: #t cell-after-column-border: #t
  cell-before-column-margin: 2pt cell-after-column-margin: 2pt
  (make paragraph font-size: 8pt line-spacing: 10pt (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
