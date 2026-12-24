<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))

(element cookbook
  (make simple-page-sequence
    font-family-name: (debug (inherited-font-family-name))
    font-size:        (debug (inherited-font-size))
    font-weight:      (debug (inherited-font-weight))
    font-posture:     (debug (inherited-font-posture))
    line-spacing:     (debug (inherited-line-spacing))
    quadding:         (debug (inherited-quadding))
    start-indent:     (debug (inherited-start-indent))
    (empty-sosofo)))
