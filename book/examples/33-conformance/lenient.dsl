<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; With -2, a characteristic takes a string where it wants a length or a
;; truth value, and a name that ends in a question mark may be written
;; without it.

(element doc
  (make simple-page-sequence
    (process-children)))

(element title
  (make paragraph
    font-size: "14pt"
    keep-with-next: "yes"
    (process-children)))

(element sec
  (process-children))

(element p
  (empty-sosofo))
