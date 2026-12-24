<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; A first run of a new build: the parser, the interpreter, a backend.
(element hello
  (make simple-page-sequence
    (make paragraph
      (process-children)
      (literal ", and six times seven is "
               (number->string (* 6 7))
               "."))))
