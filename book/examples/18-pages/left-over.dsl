<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define-page-model opening
  (width 105mm)
  (height 148mm)
  (region
    (x-origin 15mm) (y-origin 110mm)
    (width 78mm) (height 20mm)
    (flow about))
  (region
    (x-origin 15mm) (y-origin 18mm)
    (width 78mm) (height 85mm)))

(define-page-model following
  (width 105mm)
  (height 148mm)
  (region
    (x-origin 15mm) (y-origin 18mm)
    (width 78mm) (height 112mm)))

(element almanac
  (make page-sequence
    initial-page-models: (list opening)
    repeat-page-models: (list following)
    font-size: 9pt
    line-spacing: 12pt
    (process-children)))

(element (preface p)
  (make paragraph
    label: 'about
    (process-children)))

(element title
  (make paragraph
    font-weight: 'bold
    keep-with-next?: #t
    (process-children)))

(element p
  (make paragraph
    (process-children)))

(element note
  (make paragraph
    font-posture: 'italic
    (process-children)))
