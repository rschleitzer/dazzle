<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; a rule that is a style: laid around what the element's other rule makes
(element title
  font-weight: 'bold)

(element title
  (make paragraph
    (process-children)))

(element doc
  (make simple-page-sequence
    (process-matching-children "title")))
