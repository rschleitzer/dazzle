<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(define (with-commas nodes)
  (cond ((node-list-empty? nodes)
         (empty-sosofo))
        ((node-list-empty? (node-list-rest nodes))
         (sosofo-append
           (process-node-list (node-list-first nodes))
           (literal ".")))
        (else
         (sosofo-append
           (process-node-list (node-list-first nodes))
           (literal ", ")
           (with-commas (node-list-rest nodes))))))

(define (stars n)
  (if (= n 0)
      (empty-sosofo)
      (sosofo-append (literal "*") (stars (- n 1)))))

(element cookbook
  (make simple-page-sequence
    (process-children)))

(element recipe
  (sosofo-append
    (process-matching-children "title")
    (make paragraph
      (literal "You need: ")
      (with-commas
        (select-elements (descendants (current-node)) "item")))
    (process-matching-children "steps")))

(element title
  (make paragraph
    font-weight: 'bold
    (process-children)
    (literal " ")
    (stars (string->number
             (or (attribute-string "serves" (parent)) "0")))))

(element step (make paragraph (process-children)))
