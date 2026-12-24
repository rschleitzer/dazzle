<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class formatting-instruction
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")

(define newline "
")

(define (line #!rest strings)
  (make formatting-instruction
    data: (string-append (apply string-append strings) newline)))

(define (name-of node)
  (attribute-string "name" node))

(define (records)
  (select-elements (children (current-node)) "record"))

;; Set with -V stubs: write the files that are edited by hand afterwards.
(define stubs #f)

(element schema
  (make directory
    path: "project"
    (make directory
      path: "generated"
      (with-mode base (process-node-list (records))))
    (if stubs
        (make directory
          path: "src"
          (with-mode stub (process-node-list (records))))
        (empty-sosofo))))

(mode base
  (element record
    (make entity
      system-id: (string-append (name-of (current-node)) "_base.txt")
      (line "Generated. Do not edit."))))

(mode stub
  (element record
    (make entity
      system-id: (string-append (name-of (current-node)) ".txt")
      (line "Made once for " (name-of (current-node))
            ". Yours to edit from here on."))))
