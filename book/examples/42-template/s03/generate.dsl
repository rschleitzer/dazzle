<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")

(element schema
  (check-file))

(define (create-file filename content)
  (make entity
    system-id: filename
    (make formatting-instruction
      data: content)))

(define (check-file)
  (create-file
    "shop.generated/check.py"
    ""))
