<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; A document of some pages for tests/dazzle/session.sh, which types into
;; it: paragraphs, a phrase in a paragraph, text joined to the text around
;; it, a rule that takes the white space off, lines kept as they are, a
;; table. The title is set three times -- where it is, in the head of every
;; page in a mode, and in the foot as a STRING the stylesheet makes of it:
;; that last one is what a key in the title cannot make anew. And a note
;; has its number among the notes: what a note that comes in or goes does
;; not make anew in the notes behind it. And sections.sgml is that
;; document in parts, and parts in parts: each sets what is in it further
;; in than it is itself, so what a paragraph is made with is said by
;; every part around it.
(define (the-title)
  (select-elements (children (current-node)) "TITLE"))
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 110mm
    left-margin: 10mm right-margin: 10mm top-margin: 16mm bottom-margin: 14mm
    header-margin: 6mm footer-margin: 6mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    center-header: (with-mode head (process-node-list (the-title)))
    left-footer: (literal (data (the-title)))
    right-footer: (page-number-sosofo)
    (process-children)))
(mode head
  (element title (make sequence font-posture: 'italic font-size: 8pt (process-children))))
(element title
  (make paragraph font-size: 14pt line-spacing: 18pt font-weight: 'bold space-after: 6pt
    (process-children)))
(element p
  (make paragraph quadding: 'justify space-after: 5pt (process-children)))
(element note
  (make paragraph space-after: 5pt start-indent: 8mm
    (make sequence font-weight: 'bold
      (literal "Note " (format-number (child-number) "1") ": "))
    (process-children)))
(element sec
  (make display-group start-indent: (+ (inherited-start-indent) 4mm) space-before: 3pt
    (process-children)))
(element head
  (make paragraph font-weight: 'bold font-size: 11pt space-after: 3pt keep-with-next?: #t
    (process-children)))
(element trim
  (make paragraph space-after: 5pt (process-children-trim)))
(element em (make sequence font-posture: 'italic (process-children)))
;; no flow object of its own: its text is one with the text around it
(element plain (process-children))
;; (in a narrow column, so that its lines are broken: the line that goes
;; on is indented and the one that was broken has a character at its end,
;; which a key in it moves)
(element pre
  (make paragraph font-family-name: "Courier" font-size: 9pt line-spacing: 11pt
    lines: 'asis-wrap asis-wrap-indent: 10pt asis-wrap-char: #\\ end-indent: 40mm
    input-whitespace-treatment: 'preserve space-after: 5pt
    (process-children)))
(element tbl
  (make table space-after: 5pt
    (make table-column width: 25mm)
    (make table-column width: 70mm)
    (make table-part (process-children))))
(element r (make table-row (process-children)))
(element c
  (make table-cell cell-before-row-margin: 1mm cell-after-row-margin: 1mm
    cell-before-column-margin: 1mm cell-after-column-margin: 1mm
    (make paragraph (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
