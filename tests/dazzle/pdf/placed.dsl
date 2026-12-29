<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
;; An external graphic that is a PDF (placed/): its first page, at the size
;; a reader shows it in -- of what its /CropBox leaves, turned as its /Rotate
;; says.
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 160mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-size: 10pt line-spacing: 14pt
    (process-children)))
(element p (make paragraph space-before: 2mm (process-children)))
(element fig
  (make external-graphic
    display?: #t
    space-before: 3mm
    entity-system-id: (attribute-string "file")))
</style-specification-body>
</style-specification>
</style-sheet>
