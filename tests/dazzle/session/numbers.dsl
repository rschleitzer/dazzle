<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; Paragraphs that say their numbers, for tests/dazzle/session.mjs: the
;; number of a paragraph among all of the document (element-number), among
;; those of its part (child-number) and by part and paragraph
;; (element-number-list). The interpreter keeps where it counted to, and a
;; changed document is another grove: a number worked out for an element
;; that a change processed must be that of the document as it is now.
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 110mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    (process-children)))
(element sec (process-children))
(define (numbers)
  (string-append
    (number->string (element-number)) " "
    (number->string (child-number)) " "
    (format-number-list (element-number-list (list "sec" "p")) "1" ".")))
(element p
  (make paragraph space-after: 4pt
    (literal (numbers) ": ")
    (process-children)))
(element q
  (make paragraph space-after: 4pt
    (literal "q " (number->string (element-number)) ": ")
    (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
