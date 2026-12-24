<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; A class and a characteristic the engine has never heard of, and the
;; footnote of the TeX backend.

(declare-flow-object-class gadget
  "UNREGISTERED::Nobody//Flow Object Class::gadget")

(declare-flow-object-class page-footnote
  "UNREGISTERED::Sebastian Rahtz//Flow Object Class::page-footnote")

(declare-characteristic sparkle
  "UNREGISTERED::Nobody//Characteristic::sparkle" 0)

(element leaflet
  (make simple-page-sequence
    (process-matching-children "p")))

(element p
  (case (child-number)
    ((1) (make paragraph
           sparkle: 7
           (make gadget
             colour: 'red
             (literal "[in a gadget] "))
           (process-children)))
    ((2) (make paragraph
           (make page-footnote
             (literal "[in a footnote] "))
           (process-children)))
    ((3) (make paragraph
           (make gadget)))
    (else (empty-sosofo))))
