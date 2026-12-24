<!DOCTYPE STYLE-SHEET PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<Style-Sheet>
<STYLE-SPECIFICATION ID="Main">
<style-specification-body>

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

(element note
  (say "a note, from capitals"))

</STYLE-SPECIFICATION-BODY>
</STYLE-SPECIFICATION>
</STYLE-SHEET>
