<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element recipe
  (sosofo-append
    (process-matching-children "title")
    (make paragraph
      (literal "For " (attribute-string "serves") " people. ")
      (literal "You need: ")
      (process-matching-children "ingredients"))
    (process-matching-children "steps" "note")))

(element title (make paragraph font-size: 16pt (process-children)))
(element item  (sosofo-append (process-children) (literal "; ")))
(element step  (make paragraph (process-children)))
(element note  (make paragraph (process-children)))
