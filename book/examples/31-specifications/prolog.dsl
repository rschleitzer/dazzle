<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(define (say text)
  (make formatting-instruction
    data: (string-append text "
")))

;; cadr is defined by the prolog, and length is a primitive.
(define (cadr items)
  "my own cadr")

(define (length items)
  -1)

(element note
  (sosofo-append
    (say (cadr '(1 2 3)))
    (say (number->string (length '(1 2 3))))))
