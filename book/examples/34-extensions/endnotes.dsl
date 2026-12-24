<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; What the engine sets today: the notes numbered where they are made,
;; and set once more, in a mode, behind the text.

(define (number-of note)
  (number->string (element-number note)))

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
    (process-children)
    (make rule
      orientation: 'horizontal
      length: 20mm
      line-thickness: 0.5pt
      space-before: 6pt
      space-after: 4pt)
    (with-mode notes
      (process-node-list
        (select-elements (descendants (current-node)) "note")))))

(element p
  (make paragraph
    space-after: 6pt
    (process-children)))

(element note
  (make sequence
    font-size: 6pt
    position-point-shift: 3pt
    (literal (number-of (current-node)))))

(mode notes
  (element note
    (make paragraph
      font-size: 7pt
      line-spacing: 9pt
      (literal (number-of (current-node)) " ")
      (process-children))))
