<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define-page-model two-up
  (width 148mm)
  (height 105mm)
  (region
    (x-origin 15mm) (y-origin 15mm)
    (width 56mm) (height 75mm))
  (region
    (x-origin 77mm) (y-origin 15mm)
    (width 56mm) (height 75mm)))

(element almanac
  (make page-sequence
    repeat-page-models: (list two-up)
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
