<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title
  (make paragraph
    font-size: 24pt
    (process-children)))

(element (recipe title)
  (make paragraph
    font-size: 16pt
    (process-children)))

(element intro       (make paragraph (process-children)))
(element item        (make paragraph (process-children)))
(element step        (make paragraph (process-children)))
(element note        (make paragraph (process-children)))

(element em
  (make sequence
    font-posture: 'italic
    (process-children)))
