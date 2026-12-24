<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-matching-children "recipe")))

(element recipe
  (sosofo-append
    (process-matching-children "title")
    (with-mode brief
      (process-matching-children "steps"))))

(mode brief
  (element step
    (sosofo-append
      (process-children)
      (literal " "))))

(element title (make paragraph font-weight: 'bold (process-children)))
(element steps (make paragraph (process-children)))
(element step  (make paragraph (process-children)))
(element em    (make sequence font-posture: 'italic (process-children)))
