<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element almanac
  (make simple-page-sequence
    (make included-container-area
      display?: #t
      width: 30mm
      height: 20pt
      overflow-action: 'error
      (make paragraph (literal "one"))
      (make paragraph (literal "two"))
      (make paragraph (literal "three")))))
