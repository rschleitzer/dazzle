<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- an included-container-area that goes on in further areas of its size
     (overflow-action: 'repeat, the initial value), and a line in it that is
     higher than any of them -->
(define-page-model first (width 100mm) (height 100mm)
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 80mm)))
(element doc (make page-sequence initial-page-models: (list first) font-size: 10pt line-spacing: 12pt (process-children)))
(element to (empty-sosofo))
(element p (make included-container-area display?: #t width: 40mm height: 20pt
  (make paragraph (literal "one"))
  (make paragraph font-size: 24pt line-spacing: 28pt (literal "high"))
  (make paragraph (literal "three"))))
