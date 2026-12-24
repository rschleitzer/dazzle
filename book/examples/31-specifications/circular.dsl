<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification id="one" use="two">
<style-specification-body>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

(element note
  (say "one"))

</style-specification-body>
</style-specification>
<style-specification id="two" use="one">
<style-specification-body>

(define who "two")

</style-specification-body>
</style-specification>
</style-sheet>
