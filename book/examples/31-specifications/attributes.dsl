<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification id="main" desc="For notes." partial="complete">
<style-specification-body>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

(element note
  (say "a note"))

</style-specification-body>
</style-specification>
</style-sheet>
