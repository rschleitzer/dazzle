<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (bulleted content)
  (make paragraph
    start-indent: 5mm
    (literal "- ")
    content))

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element title (make paragraph font-weight: 'bold (process-children)))
(element intro (make paragraph (process-children)))
(element step  (make paragraph (process-children)))

(element item
  (bulleted (process-children)))

(element ingredients
  (sosofo-append
    (make paragraph
      (literal
        (number->string (node-list-length (children (current-node))))
        " ingredients"))
    (process-children)))

(element note
  (make paragraph
    (literal
      (if (and (first-sibling?) (last-sibling?))
          "Note: "
          (string-append "Note " (number->string (child-number)) ": ")))
    (process-children)))
