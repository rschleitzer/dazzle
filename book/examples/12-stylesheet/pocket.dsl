<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY cookbook SYSTEM "cookbook.dsl" CDATA DSSSL>
]>
<style-sheet>
<style-specification use="cookbook">
<style-specification-body>

;; The cookbook for the pocket.

(define %page-width%   105mm)
(define %page-height%  148mm)
(define %margin%       12mm)
(define %body-size%    9pt)
(define %indent%       6mm)

(element note
  (make paragraph
    font-posture: 'italic
    space-before: 2mm
    (process-children)))

</style-specification-body>
</style-specification>
<external-specification id="cookbook" document="cookbook">
</style-sheet>
