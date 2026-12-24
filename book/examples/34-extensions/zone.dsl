<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The standard's way: the columns of a column set have a zone for
;; footnotes, and a flow map sends what is labelled "note" into it.

(define-column-set-model with-notes
  (column-subset
    (flow ((#f body-text) (note footnote)))
    (column (x-origin 0mm) (width 85mm))))

(element story
  (make simple-page-sequence
    page-width: 105mm
    page-height: 74mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (make column-set-sequence
      column-set-model: with-notes
      (process-children))))

(element p
  (make paragraph
    space-after: 6pt
    (process-children)))

(element note
  (sosofo-append
    (literal "*")
    (make paragraph
      label: 'note
      font-size: 7pt
      line-spacing: 9pt
      (literal "* ")
      (process-children))))
