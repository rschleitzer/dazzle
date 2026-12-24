<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

<!-- What the specifications of other files use. -->

<style-sheet>
<style-specification id="text">
<style-specification-body>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

(define who "text, of lib.dsl")

</style-specification-body>
</style-specification>
<style-specification id="loud" use="text">
<style-specification-body>

(define who "loud, of lib.dsl")

</style-specification-body>
</style-specification>
</style-sheet>
