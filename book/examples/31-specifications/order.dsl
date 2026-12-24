<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification id="top" use="left right">
<style-specification-body>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

(define a "top")

(element note
  (sosofo-append
    (say (string-append "a is of " a))
    (say (string-append "b is of " b))
    (say (string-append "c is of " c))
    (say (string-append "d is of " d))
    (process-children)))

</style-specification-body>
</style-specification>
<style-specification id="left" use="deep">
<style-specification-body>

(define a "left")
(define b "left")

(element p
  (say "a paragraph, by left"))

</style-specification-body>
</style-specification>
<style-specification id="right">
<style-specification-body>

(define a "right")
(define b "right")
(define c "right")

(element p
  (say "a paragraph, by right"))

</style-specification-body>
</style-specification>
<style-specification id="deep">
<style-specification-body>

(define a "deep")
(define b "deep")
(define c "deep")
(define d "deep")

</style-specification-body>
</style-specification>
</style-sheet>
