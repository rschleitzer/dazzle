<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    font-size: 11pt
    line-spacing: 14pt
    (process-children)))

(element title
  (make paragraph
    font-size: 14pt
    font-weight: 'bold
    space-after: 6pt
    (process-children)))

(element ingredients
  (make display-group
    start-indent: 10mm
    font-size: 9pt
    space-before: 6pt
    space-after: 6pt
    (process-children)))

(element intro (make paragraph (process-children)))
(element item  (make paragraph (process-children)))
(element step  (make paragraph (process-children)))
(element note  (make paragraph (process-children)))
