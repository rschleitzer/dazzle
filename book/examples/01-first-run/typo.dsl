<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element note  (make simple-page-sequence (process-children)))
(element title (make paragraf font-size: 18pt (process-children)))
(element para  (make paragraph font-sise: 12pt (process-children)))
(element em    (make sequence font-posture: 'italic (process-children))
