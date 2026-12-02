<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- a drawing (odd.svg) with what is not drawn as it stands: an element that
     is not known, with a shape in it; a gradient as what a shape is filled
     with; opacity; dashes; text that is turned; the data of a path with a
     command there is none of; a transform that is not known -->
(define-page-model first (width 100mm) (height 100mm)
  (region (x-origin 10mm) (y-origin 10mm) (width 80mm) (height 80mm)))
(element doc (make page-sequence initial-page-models: (list first) font-size: 10pt line-spacing: 12pt (process-children)))
(element to (empty-sosofo))
(element p (make external-graphic display?: #t entity-system-id: "odd.svg"))
