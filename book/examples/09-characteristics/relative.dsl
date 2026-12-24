<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element cookbook
  (make simple-page-sequence
    font-size: 11pt
    line-spacing: 14pt
    (process-children)))

(element title
  (make paragraph
    font-size: (* 2 (inherited-font-size))
    line-spacing: (* 1.2 (actual-font-size))
    (process-children)))

(element (recipe title)
  (make paragraph
    font-size: (* 1.5 (inherited-font-size))
    line-spacing: (* 1.2 (actual-font-size))
    (process-children)))

(element intro
  (make paragraph
    font-posture: 'italic
    (process-children)))

(element item (make paragraph (process-children)))
(element step (make paragraph (process-children)))

(element note
  (make paragraph
    font-size: (* 0.8 (inherited-font-size))
    start-indent: (+ (inherited-start-indent) 10mm)
    (process-children)))

(element em
  (make sequence
    font-posture: (if (equal? (inherited-font-posture) 'italic)
                      'upright
                      'italic)
    (process-children)))
