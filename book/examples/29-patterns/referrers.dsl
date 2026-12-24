<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY text.dsl   SYSTEM "text.dsl"   CDATA DSSSL>
  <!ENTITY schema.dsl SYSTEM "schema.dsl" CDATA DSSSL>
]>

<!-- For each record, the fields that refer to it. -->

<style-sheet>
<style-specification id="referrers" use="text schema">
<style-specification-body>

;; All fields of a schema that refer to something, each as a pair of
;; the name referred to and the field.
(define (references schema)
  (let loop ((rest (node-list->list
                     (select-elements (descendants schema) "field")))
             (found '()))
    (cond ((null? rest) (reverse found))
          ((attribute-string "of" (car rest))
           (loop (cdr rest)
                 (cons (cons (attribute-string "of" (car rest)) (car rest))
                       found)))
          (else (loop (cdr rest) found)))))

;; The fields, among such pairs, that refer to a name.
(define (referring name references)
  (cond ((null? references) '())
        ((equal? (car (car references)) name)
         (cons (cdr (car references))
               (referring name (cdr references))))
        (else (referring name (cdr references)))))

(define (full-name field)
  (string-append (name-of (parent field)) "." (name-of field)))

(element schema
  (let ((all (references (current-node))))
    (apply sosofo-append
           (map (lambda (record)
                  (let ((fields (referring (name-of record) all)))
                    (line (name-of record) ": "
                          (if (null? fields)
                              "nothing refers to it"
                              (join (map full-name fields) ", ")))))
                (records (current-node))))))

</style-specification-body>
</style-specification>
<external-specification id="text"   document="text.dsl"   specid="text">
<external-specification id="schema" document="schema.dsl" specid="schema">
</style-sheet>
