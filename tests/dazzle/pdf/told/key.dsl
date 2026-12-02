<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- a key decoration-area does not have -->
(define-page-model first (width 100mm) (height 100mm)
  (decorate (decoration-area (literal "x") placement-point: 1mm))
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 60mm) (flow #f to)))
(define-page-model next (width 100mm) (height 100mm) (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 80mm)))
(element doc (make page-sequence initial-page-models: (list first) repeat-page-models: (list next) font-size: 10pt line-spacing: 12pt (process-children)))
(element to (make paragraph label: (quote to) (process-children)))
(element p (make paragraph (process-children)))
