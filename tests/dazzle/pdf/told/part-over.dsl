<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- the header and the footer of a region generate more than their height
     holds: on the first page only, the page after it has room for them -->
(define (three)
  (make sequence font-size: 8pt line-spacing: 10pt
    (make paragraph (literal "one"))
    (make paragraph (literal "two"))
    (make paragraph (literal "three"))))
(define-page-model first (width 100mm) (height 100mm)
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 80mm)
    (header (height 5mm) (generate (three)))
    (footer (height 10pt) (generate (three)))))
(define-page-model next (width 100mm) (height 100mm)
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 80mm)
    (header (height 30pt) (generate (three)))
    (footer (height 20mm) (generate (three)))))
(element doc (make page-sequence initial-page-models: (list first) repeat-page-models: (list next) font-size: 10pt line-spacing: 12pt (process-children)))
(element to (make paragraph break-after: 'page (process-children)))
(element p (make paragraph (process-children)))
