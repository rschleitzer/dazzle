<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The text of the document, and how many characters the engine read it as.
(element greeting
  (make simple-page-sequence
    (make paragraph
      (process-children)
      (literal ": "
               (number->string (string-length (data (current-node))))
               " characters"))))
