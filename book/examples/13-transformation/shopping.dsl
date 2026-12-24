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

(define (ingredient item)
  (let ((amount (attribute-string "amount" item))
        (unit   (attribute-string "unit" item)))
    (string-append (if amount (string-append amount " ") "")
                   (if unit (string-append unit " ") "")
                   (data item))))

(element cookbook
  (make entity
    system-id: "shopping.txt"
    (line "Shopping for: " (data (title-of (current-node))))
    (process-matching-children "recipe")))

(element recipe
  (sosofo-append
    (line)
    (line (data (title-of (current-node)))
          " (" (or (attribute-string "serves") "?") ")")
    (process-matching-children "ingredients")))

(element item
  (line "  [ ] " (ingredient (current-node))))
