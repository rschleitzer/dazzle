<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY cookbook SYSTEM "cookbook.dsl" CDATA DSSSL>
]>
<style-sheet>
<style-specification use="cookbook">
<style-specification-body>

;; The cookbook in large print, on A4, with bullets.

(define %page-width%   210mm)
(define %page-height%  297mm)
(define %margin%       30mm)
(define %body-size%    14pt)

(element item
  (make paragraph
    first-line-start-indent: (- %indent%)
    (make line-field
      field-width: %indent%
      (literal "-"))
    (amount-of (current-node))
    (process-children)))

</style-specification-body>
</style-specification>
<external-specification id="cookbook" document="cookbook">
</style-sheet>
