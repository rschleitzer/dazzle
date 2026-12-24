<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification>
<standard-chars>dot 8226 ring 8728</standard-chars>
<style-specification-body>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

(element note
  (say (string #\dot #\space #\ring)))

</style-specification-body>
</style-specification>
</style-sheet>
