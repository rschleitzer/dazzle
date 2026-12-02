<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; included-container-area in the PDF: what is clipped, turned and scaled
;; stands between a q and its Q -- the rectangle of the area as the clipping
;; path, the turn and the scale as one matrix about a corner of the area.
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 12pt line-spacing: 16pt
    (process-children)))
(element cut
  (make included-container-area display?: #t width: 30mm height: 24pt
        overflow-action: 'truncate space-after: 6pt
    (make paragraph (process-children))))
(element up
  (make included-container-area display?: #t width: 10mm height: 30mm
        contents-rotation: 90
    (make paragraph (process-children))))
(element down
  (make included-container-area display?: #t width: 10mm height: 30mm
        contents-rotation: 270 display-alignment: 'end
    (make paragraph (process-children))))
(element half
  (make included-container-area display?: #t width: 50mm height: 10mm
        scale: 0.5 contents-alignment: 'end
    (make paragraph (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
