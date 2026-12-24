<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")

;; A page with a region for the title above the region for the text.
(define-page-model two-regions
  (width 105mm)
  (height 74mm)
  (region
    (x-origin 10mm) (y-origin 46mm)
    (width 85mm) (height 18mm)
    (flow heading))
  (region
    (x-origin 10mm) (y-origin 10mm)
    (width 85mm) (height 32mm)))

(element voyage
  (make page-sequence
    repeat-page-models: (list two-regions)
    font-size: 9pt
    line-spacing: 11pt
    (process-children)))

(element title
  (make paragraph
    label: 'heading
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
