<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    font-family-name: "Times New Roman"
    font-size: 11pt
    line-spacing: 14pt
    (process-children)))

(element title
  (make paragraph
    font-size: 20pt
    line-spacing: 24pt
    font-weight: 'bold
    (process-children)))

(element (recipe title)
  (make paragraph
    font-size: 14pt
    line-spacing: 18pt
    font-weight: 'bold
    (process-children)))

(element intro
  (make paragraph
    font-posture: 'italic
    (process-children)))

(element item (make paragraph (process-children)))
(element step (make paragraph (process-children)))
(element note (make paragraph (process-children)))

(element em
  (make sequence
    font-weight: 'bold
    (process-children)))
