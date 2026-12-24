<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-matching-children "title")
    (make paragraph
      space-before: 12pt
      (literal "In this book:"))
    (process-node-list
      (select-elements (descendants (current-node)) '("recipe" "title")))
    (process-matching-children "recipe")))

(element title
  (make paragraph
    font-size: 16pt
    font-weight: 'bold
    space-before: 12pt
    (process-children)))

(default (empty-sosofo))
(element recipe (process-matching-children "title"))
