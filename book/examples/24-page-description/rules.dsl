<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(element report
  (make simple-page-sequence
    page-width: 70mm
    page-height: 40mm
    left-margin: 5mm
    right-margin: 5mm
    top-margin: 5mm
    bottom-margin: 5mm
    font-size: 10pt
    line-spacing: 12pt
    (process-children)))

;; A section sets its title itself, as a heading, and then the rest.
(element section
  (sosofo-append
    (make paragraph
      font-weight: 'bold
      space-after: 4pt
      (with-mode heading
        (process-first-descendant "title")))
    (process-children)))

(mode heading
  (element title
    (process-children)))

(element title
  (empty-sosofo))

(element p
  (make paragraph
    (process-children)))

(element t
  (make sequence
    font-posture: 'italic
    (process-children)))
