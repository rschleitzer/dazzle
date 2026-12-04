<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<style-specification-body>
(element doc
  (make simple-page-sequence
    page-width: 220pt page-height: 200pt
    left-margin: 20pt right-margin: 20pt top-margin: 20pt bottom-margin: 20pt
    font-family-name: "Tiny Kern" font-size: 12pt line-spacing: 16pt
    (process-children)))
(element p (make paragraph space-before: 8pt (process-children)))
(element k (make paragraph space-before: 8pt kern?: #t (process-children)))
(element i (make sequence kern?: #t (process-children)))
</style-specification-body>
</style-specification>
</style-sheet>
