<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")

(element word
  (make element
    attributes: (list (list "characters"
                            (number->string
                              (string-length (data (current-node))))))
    (process-children)))
