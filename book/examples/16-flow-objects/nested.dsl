<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(root
  (make simple-page-sequence
    page-width: 148mm
    page-height: 105mm
    (make paragraph
      (literal "The outer paragraph begins, ")
      (make paragraph
        (literal "an inner paragraph stands in it,"))
      (literal " and the outer paragraph goes on."))
    (make simple-page-sequence
      page-width: 105mm
      page-height: 148mm
      (make paragraph
        (literal "A page sequence in a page sequence.")))
    (make paragraph
      (literal "The outer page sequence goes on."))))
