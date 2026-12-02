<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- nothing to tell: a header whose rule has a length that is worked out when it is set, where no node is the current one -->
(define-page-model first (width 100mm) (height 100mm)
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 60mm)
    (header (generate (make paragraph (make rule orientation: 'horizontal length: (car (list 30mm))))))))
(define-page-model next (width 100mm) (height 100mm) (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 80mm)))
(element doc (make page-sequence initial-page-models: (list first) repeat-page-models: (list next) font-size: 10pt line-spacing: 12pt (process-children)))
(element to (make paragraph (process-children)))
(element p (make paragraph (process-children)))
