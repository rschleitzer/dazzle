<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY sizes SYSTEM "sizes.scm">
]>

&sizes;

(mode contents
  (element subject
    (make paragraph
      (process-children))))

(element memo
  (make simple-page-sequence
    font-size: body-size
    quadding: '
    (with-mode 
    (make paragraph
      font-size: (h
