<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; A long name in running text: a line ends in it behind one of the
;; characters break-after-chars: names or before one of
;; break-before-chars:, with nothing put in, and where a
;; word is parted because it is wider than its line, word-wrap-char:
;; stands at the end of that line. The same paragraph with nothing said,
;; with the places, with the sign, with both; justified; the places a name
;; has and has not, each in a narrow cell of a table that holds twelve of
;; its characters, a name set in two ways among them; the entries of an
;; index; a word of the paragraph's own text; and a listing. (A name and
;; the patterns of a language: hyphens.)
(declare-characteristic break-after-chars
  "UNREGISTERED::Dazzle//Characteristic::break-after-chars" "")
(declare-characteristic break-before-chars
  "UNREGISTERED::Dazzle//Characteristic::break-before-chars" "")
(declare-characteristic word-wrap-char
  "UNREGISTERED::Dazzle//Characteristic::word-wrap-char" #f)
(define (attr name) (attribute-string name))
(element doc
  (make simple-page-sequence
    page-width: 110mm page-height: 150mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 12pt
    (process-children)))
(element h (make paragraph font-weight: 'bold font-size: 8pt space-before: 8pt keep-with-next?: #t (process-children)))
(element p
  (make paragraph
    end-indent: (if (attr "narrow") 45mm 20mm)
    quadding: (if (attr "justify") 'justify 'start)
    word-wrap-char: (if (attr "sign") #\+ #f)
    (process-children)))
;; a name with nothing said of it, with the places, with the sign, with both
(element plain (make sequence font-family-name: "Courier" (process-children)))
(element name (make sequence font-family-name: "Courier" break-after-chars: "-_/.:" (process-children)))
(element sign (make sequence font-family-name: "Courier" word-wrap-char: #\U-00AC (process-children)))
(element code (make sequence font-family-name: "Courier"
  break-after-chars: (if (attr "chars") (attr "chars") "- _ / . :")
  break-before-chars: (if (attr "before") (attr "before") "")
  word-wrap-char: #\U-00AC
  hyphenation-remain-char-count: (if (attr "three") 3 2)
  hyphenation-push-char-count: (if (attr "three") 3 2)
  (process-children)))
(element em (make sequence font-weight: 'bold font-posture: 'italic (process-children)))
(element tab (make table
  (make table-column column-number: 1 width: 46mm)
  (make table-column column-number: 2 width: 22mm)
  (make table-column column-number: 3 width: 22mm)
  (make table-part (process-children))))
(element row (make table-row (process-children)))
(element c (make table-cell cell-before-row-border: #t cell-after-row-border: #t
  cell-before-column-border: #t cell-after-column-border: #t
  cell-before-column-margin: 2pt cell-after-column-margin: 2pt
  (make paragraph font-size: 8pt line-spacing: 10pt (process-children))))
;; an entry of an index: what goes on stands in, its pages behind it
(element ix
  (make paragraph font-size: 8pt line-spacing: 10pt
    start-indent: 12pt first-line-start-indent: -12pt end-indent: 52mm
    (process-children)))
(element pre
  (make paragraph lines: 'asis-wrap font-family-name: "Courier" font-size: 8pt line-spacing: 10pt
    end-indent: 30mm
    break-after-chars: "-_/.:" word-wrap-char: (if (attr "sign") #\U-00AC #f)
    (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
