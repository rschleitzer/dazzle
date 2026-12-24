<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (title-of node)
  (node-list-first (select-elements (children node) "title")))

(element cookbook
  (make simple-page-sequence
    (process-matching-children "title")
    (with-mode contents
      (process-matching-children "recipe"))
    (make paragraph
      font-weight: 'bold
      space-before: 12pt
      (literal "Where things are used"))
    (with-mode index
      (process-node-list
        (select-elements (descendants (current-node)) "item")))))

(mode contents
  (element recipe
    (make paragraph
      (with-mode plain (process-node-list (title-of (current-node))))
      (literal " (" (or (attribute-string "serves") "?") ")"))))

(mode index
  (element item
    (make paragraph
      (process-children)
      (literal ": ")
      (with-mode plain
        (process-node-list (title-of (ancestor "recipe")))))))

(mode plain
  (element title (process-children)))

(element title
  (make paragraph
    font-size: 16pt
    font-weight: 'bold
    (process-children)))
