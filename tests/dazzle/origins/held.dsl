<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- What sets nothing at the end of an area that is filled by itself: an
     included-container-area, and the region of a port that is not the
     principal one. Each ends with a paragraph without content and an
     element whose rule makes nothing; nothing of the area is set behind
     them that could take their marks, so they are marked where the
     content of the area has got to, as at the end of a cell and of a
     footnote. -->
<style-sheet>
<style-specification>
<style-specification-body>
(define-page-model page
  (width 140mm) (height 100mm)
  (region (x-origin 90mm) (y-origin 20mm) (width 40mm) (height 60mm)
          (flow side))
  (region (x-origin 10mm) (y-origin 20mm) (width 70mm) (height 60mm) (flow #f)))
(element doc
  (make page-sequence initial-page-models: (list page) repeat-page-models: (list page)
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    (process-children)))
(element side (make sequence label: 'side (process-children)))
(element box (make included-container-area display?: #t width: 60mm height: 30mm (process-children)))
(element p (make paragraph space-after: 4pt (process-children)))
(element last (make paragraph (process-children)))
(element a (empty-sosofo))
</style-specification-body>
</style-specification>
</style-sheet>
