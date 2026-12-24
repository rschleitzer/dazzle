<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<![CDATA[

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (name-of node)
  (attribute-string "name" node))

;; A language that says in which order its letters come.
(define-language sorting
  (collate
    (order ((forward))
           #\_ #\a #\b #\c #\d #\e #\f #\g #\h #\i #\j #\k #\l #\m
           #\n #\o #\p #\q #\r #\s #\t #\u #\v #\w #\x #\y #\z)))

(declare-default-language sorting)

;; A sorted list with one more string in its place.
(define (inserted item sorted)
  (cond ((null? sorted) (list item))
        ((string<? item (car sorted)) (cons item sorted))
        (else (cons (car sorted) (inserted item (cdr sorted))))))

(define (sorted strings)
  (if (null? strings)
      '()
      (inserted (car strings) (sorted (cdr strings)))))

;; A sorted list without what is in it twice.
(define (unique sorted)
  (cond ((null? sorted) '())
        ((null? (cdr sorted)) sorted)
        ((equal? (car sorted) (car (cdr sorted))) (unique (cdr sorted)))
        (else (cons (car sorted) (unique (cdr sorted))))))

(element schema
  (apply sosofo-append
         (map line
              (unique
                (sorted
                  (map name-of
                       (node-list->list
                         (select-elements (descendants (current-node))
                                          "field"))))))))

]]>
