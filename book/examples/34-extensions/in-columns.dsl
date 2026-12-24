<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")

;; Two columns of 39 millimetres, 7 apart.
(define-column-set-model two
  (column-subset
    (column (x-origin 0mm) (width 39mm))
    (column (x-origin 46mm) (width 39mm))))

(element voyage
  (make simple-page-sequence
    page-width: 105mm
    page-height: 74mm
    left-margin: 10mm
    right-margin: 10mm
    top-margin: 10mm
    bottom-margin: 10mm
    font-size: 9pt
    line-spacing: 11pt
    (process-matching-children "title")
    (make column-set-sequence
      column-set-model: two
      (process-matching-children "p"))))

(element title
  (make paragraph
    font-weight: 'bold
    space-after: 6pt
    (process-children)))

(element p
  (make paragraph
    space-after: 6pt
    (process-children)))

(define (number-of note)
  (number->string (element-number note)))

;; The number where the note is called, raised, and the note itself.
(element note
  (sosofo-append
    (make sequence
      font-size: 6pt
      position-point-shift: 3pt
      (literal (number-of (current-node))))
    (make page-footnote
      (process-children))))

;; A paragraph of a note; the first begins with the note's number.
(element np
  (make paragraph
    font-size: 7pt
    line-spacing: 9pt
    font-weight: 'medium
    start-indent: 0pt
    (if (= (child-number) 1)
        (literal (number-of (parent)) " ")
        (empty-sosofo))
    (process-children)))
