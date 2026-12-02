<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- the width of a decorated area where it is not known: outside a placement point -->
(define-page-model first (width 100mm) (height 100mm)
  (decorate (decoration-area (make rule orientation: (quote escapement) length: (decorated-area-width))))
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 60mm) (flow #f to)))
(define-page-model next (width 100mm) (height 100mm) (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 80mm)))
(element doc (make page-sequence initial-page-models: (list first) repeat-page-models: (list next) font-size: 10pt line-spacing: 12pt (process-children)))
(element to (make paragraph label: (quote to) (process-children)))
(element p (make paragraph (process-children)))
