<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define-page-model right-hand
  (width 105mm)
  (height 148mm)
  (region
    (x-origin 20mm) (y-origin 18mm)
    (width 75mm) (height 112mm)))

(define-page-model left-hand
  (width 105mm)
  (height 148mm)
  (region
    (x-origin 10mm) (y-origin 18mm)
    (width 75mm) (height 112mm)))

(element almanac
  (make page-sequence
    repeat-page-models: (list right-hand left-hand)
    font-size: 9pt
    line-spacing: 12pt
    (process-children)))

(element title
  (make paragraph
    font-weight: 'bold
    space-before: 12pt
    space-after: 4pt
    keep-with-next?: #t
    (process-children)))

(element p
  (make paragraph
    space-after: 4pt
    (process-children)))

(element note
  (make paragraph
    font-posture: 'italic
    space-after: 4pt
    (process-children)))
