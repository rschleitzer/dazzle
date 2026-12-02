<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- widow-count and orphan-count (ISO/IEC 10179 12.6.6): the first
     orphan-count lines of a paragraph stay together at the end of an area
     and its last widow-count lines at the beginning of the next, 2 each
     where nothing is said. A page of the first sequence holds ten lines;
     each section begins a page, fills some of it and then has the paragraph
     that is broken. In the second sequence the paragraph goes on in a
     region of another width, and what goes along is broken again for it. -->
(define-page-model narrow
  (width 120mm) (height 60mm)
  (region (x-origin 10mm) (y-origin 20mm) (width 50mm) (height 17mm)))
(define-page-model wide
  (width 120mm) (height 60mm)
  (region (x-origin 10mm) (y-origin 20mm) (width 100mm) (height 30mm)))
(define (count name default)
  (let ((v (attribute-string name)))
    (if v (string->number v) default)))
(element doc (make sequence font-size: 10pt line-spacing: 12pt (process-children)))
(element simple
  (make simple-page-sequence
    page-width: 80mm page-height: 60mm
    left-margin: 10mm right-margin: 10mm top-margin: 20pt bottom-margin: 30pt
    (process-children)))
(element models
  (make page-sequence
    initial-page-models: (list narrow) repeat-page-models: (list wide)
    (process-children)))
(element s (make display-group break-before: 'page (process-children)))
(element f (make paragraph (literal "filler")))
(element h (make paragraph font-weight: 'bold keep-with-next?: #t (process-children)))
(element p
  (make paragraph
    widow-count: (count "w" 2) orphan-count: (count "o" 2)
    (process-children)))
