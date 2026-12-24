<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY text.dsl   SYSTEM "text.dsl"   CDATA DSSSL>
  <!ENTITY schema.dsl SYSTEM "schema.dsl" CDATA DSSSL>
]>

<!-- A schema as types of TypeScript. -->

<style-sheet>
<style-specification id="typescript" use="text schema">
<style-specification-body>

(declare-flow-object-class entity
  "UNREGISTERED::James Clark//Flow Object Class::entity")
(declare-flow-object-class directory
  "UNREGISTERED::Dazzle//Flow Object Class::directory")

;; ---- TypeScript -------------------------------------------------------

(define (ts-type-name node)
  (pascal-case (name-of node)))

(define (ts-property field)
  (if (equal? (type-of field) "ref")
      (string-append (camel-case (name-of field)) "Id")
      (camel-case (name-of field))))

(define (ts-type field)
  (case (type-of field)
    (("text" "date") "string")
    (("integer" "ref") "number")
    (("enum") (ts-type-name (target-of field)))
    (else (error (string-append "no TypeScript type for "
                                (type-of field))))))

;; The default of a field as TypeScript writes the value.
(define (ts-value field)
  (case (type-of field)
    (("integer") (default-of field))
    (("enum") (string-append (ts-type-name (target-of field))
                             "."
                             (pascal-case (default-of field))))
    (else (c-string (default-of field)))))

;; The description of a node as a comment, or nothing.
(define (ts-comment node depth)
  (if (doc-of node)
      (line (indent depth) "/** " (normalized (doc-of node)) " */")
      (empty-sosofo)))

(define (ts-defaults record)
  (if (some? has-default? (fields record))
      (sosofo-append
        (line)
        (line "export const " (camel-case (name-of record))
              "Defaults: Partial<" (ts-type-name record) "> = {")
        (apply sosofo-append
               (map (lambda (field)
                      (if (has-default? field)
                          (line (indent 1) (ts-property field) ": "
                                (ts-value field) ",")
                          (empty-sosofo)))
                    (fields record)))
        (line "};"))
      (empty-sosofo)))

(mode ts
  (element enum
    (sosofo-append
      (line)
      (ts-comment (current-node) 0)
      (line "export enum " (ts-type-name (current-node)) " {")
      (process-matching-children "value")
      (line "}")))

  (element value
    (sosofo-append
      (ts-comment (current-node) 1)
      (line (indent 1) (pascal-case (name-of (current-node)))
            " = " (c-string (name-of (current-node))) ",")))

  (element record
    (sosofo-append
      (line)
      (ts-comment (current-node) 0)
      (line "export interface " (ts-type-name (current-node)) " {")
      (line (indent 1) "id: number;")
      (process-matching-children "field")
      (line "}")
      (ts-defaults (current-node))))

  (element field
    (sosofo-append
      (ts-comment (current-node) 1)
      (line (indent 1)
            (ts-property (current-node))
            (if (required? (current-node)) "" "?")
            ": "
            (ts-type (current-node))
            ";"))))

;; The file of the types. Called where the schema is the current node.
(define (ts-file)
  (make entity
    system-id: (string-append (name-of (current-node)) ".ts")
    (notice "//" (name-of (current-node)))
    (with-mode ts (process-children))))

;; The description of the schema is in no file.
(element doc (empty-sosofo))

</style-specification-body>
</style-specification>
<external-specification id="text"   document="text.dsl"   specid="text">
<external-specification id="schema" document="schema.dsl" specid="schema">
</style-sheet>
