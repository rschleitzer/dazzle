<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (title-of node)
  (node-list-first (select-elements (children node) "title")))

(element cookbook
  (sosofo-append
    (make entity
      system-id: "titles.txt"
      (with-mode titles (process-matching-children "recipe")))
    (make entity
      system-id: "ingredients.csv"
      (line "recipe,amount,unit,ingredient")
      (with-mode csv
        (process-node-list
          (select-elements (descendants (current-node)) "item"))))))

(mode titles
  (element recipe
    (line (number->string (child-number)) ". "
          (data (title-of (current-node))))))

(mode csv
  (element item
    (line (id (ancestor "recipe")) ","
          (or (attribute-string "amount") "") ","
          (or (attribute-string "unit") "") ","
          (data (current-node)))))
