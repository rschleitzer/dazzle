<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<!-- What stands between the words of a line and is no text operation: a
     blank beside a zero width space (the two are not one run of white
     space: a blank behind such a space is a blank), and an area in a
     line (an included-container-area that is not displayed), which is a
     box: a run of no characters, as a formula is. -->
<style-sheet>
<style-specification>
<style-specification-body>
(element doc
  (make simple-page-sequence
    page-width: 120mm page-height: 80mm
    left-margin: 10mm right-margin: 10mm top-margin: 10mm bottom-margin: 10mm
    font-family-name: "Helvetica" font-size: 10pt line-spacing: 13pt
    (process-children)))
(element p (make paragraph space-after: 4pt (process-children)))
(element em (make sequence font-posture: 'italic (process-children)))
(element box
  (make included-container-area display?: #f width: 25mm height: 10pt
    (make paragraph font-size: 8pt line-spacing: 9pt (process-children))))
</style-specification-body>
</style-specification>
</style-sheet>
