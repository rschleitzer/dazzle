<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (serves-line recipe)
  (let ((serves (attribute-string "serves" recipe)))
    (if serves
        (make paragraph
          font-posture: 'italic
          (literal "Serves " serves "."))
        (empty-sosofo))))

(define (course-line recipe)
  (case (attribute-string "course" recipe)
    (("starter") (make paragraph (literal "To begin with.")))
    (("dessert") (make paragraph (literal "To finish.")))
    (else        (empty-sosofo))))

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element recipe
  (sosofo-append
    (process-matching-children "title")
    (serves-line (current-node))
    (course-line (current-node))
    (process-matching-children "steps")))

(element title (make paragraph font-weight: 'bold (process-children)))
(element step  (make paragraph (process-children)))
