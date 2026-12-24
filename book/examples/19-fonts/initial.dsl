<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(root
  (make simple-page-sequence
    (make paragraph
      (literal "unnamed"))
    (make paragraph
      font-family-name: (inherited-font-family-name)
      (literal "inherited"))
    (make paragraph
      font-family-name: "iso-serif"
      (literal "named"))))
