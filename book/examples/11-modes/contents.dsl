<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-matching-children "title")
    (make paragraph
      space-before: 12pt
      (literal "In this book:"))
    (with-mode contents
      (process-matching-children "recipe"))
    (process-matching-children "recipe")))

(mode contents
  (element recipe
    (make paragraph
      start-indent: 5mm
      (literal (number->string (child-number)) ". ")
      (process-matching-children "title")))

  (element title
    (process-children)))

(element title
  (make paragraph
    font-size: 16pt
    font-weight: 'bold
    space-before: 12pt
    (process-children)))

(default (empty-sosofo))
(element recipe (process-matching-children "title"))
