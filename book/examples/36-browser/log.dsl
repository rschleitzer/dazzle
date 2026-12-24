<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The title of the log, as a string: it stands at the foot of every page.
(define (log-title)
  (data (select-elements (children (current-node)) "title")))

(element log
  (make simple-page-sequence
    page-width: 74mm
    page-height: 105mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 12mm
    font-family-name: "Helvetica"
    font-size: 9pt
    line-spacing: 12pt
    left-footer: (literal (log-title))
    right-footer: (page-number-sosofo)
    (process-children)))

(element title
  (make paragraph
    font-size: 13pt
    line-spacing: 16pt
    font-weight: 'bold
    space-after: 8pt
    (process-children)))

(element entry
  (make display-group
    space-after: 6pt
    (process-children)))

(element day
  (make paragraph
    font-weight: 'bold
    keep-with-next?: #t
    (process-children)))

(element p
  (make paragraph
    (process-children)))

(element em
  (make sequence
    font-posture: 'italic
    (process-children)))
