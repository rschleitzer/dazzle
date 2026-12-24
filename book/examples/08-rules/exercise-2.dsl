<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element recipe
  (sosofo-append
    (process-matching-children "title" "ingredients" "steps")
    (process-matching-children "intro")))

(element title (make paragraph font-size: 16pt (process-children)))
(element intro (make paragraph (process-children)))
(element item  (make paragraph (process-children)))
(element step  (make paragraph (process-children)))
