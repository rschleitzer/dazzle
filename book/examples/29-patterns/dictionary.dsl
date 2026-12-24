<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
  <!ENTITY text.dsl   SYSTEM "text.dsl"   CDATA DSSSL>
  <!ENTITY schema.dsl SYSTEM "schema.dsl" CDATA DSSSL>
]>

<!-- A schema as a document for people: its data dictionary. -->

<style-sheet>
<style-specification id="dictionary" use="text schema">
<style-specification-body>

(define (described node)
  (if (doc-of node)
      (literal " " (normalized (doc-of node)))
      (empty-sosofo)))

;; What a field holds, in words.
(define (kind field)
  (case (type-of field)
    (("ref") (string-append "a reference to "
                            (name-of (target-of field))))
    (("enum") (string-append "one of "
                             (join (map name-of (values-of (target-of field)))
                                   ", ")))
    (else (type-of field))))

(element schema
  (make simple-page-sequence
    page-width: 148mm
    page-height: 210mm
    left-margin: 20mm
    right-margin: 20mm
    top-margin: 20mm
    bottom-margin: 20mm
    font-size: 10pt
    line-spacing: 13pt
    (make paragraph
      font-size: 16pt
      line-spacing: 20pt
      font-weight: 'bold
      (literal "The schema " (name-of (current-node))))
    (make paragraph
      (literal (normalized (doc-of (current-node)))))
    (process-matching-children "record")))

(element record
  (make display-group
    space-before: 13pt
    (make paragraph
      font-weight: 'bold
      keep-with-next?: #t
      (literal (name-of (current-node))))
    (make paragraph
      keep-with-next?: #t
      (literal (normalized (doc-of (current-node)))))
    (process-matching-children "field")))

(element field
  (make paragraph
    start-indent: 8mm
    first-line-start-indent: -8mm
    (make sequence
      font-family-name: "Courier"
      (literal (name-of (current-node))))
    (literal ": " (kind (current-node)))
    (literal (if (required? (current-node)) ", required" ""))
    (literal (if (default-of (current-node))
                 (string-append ", by default " (default-of (current-node)))
                 ""))
    (literal ".")
    (described (current-node))))

</style-specification-body>
</style-specification>
<external-specification id="text"   document="text.dsl"   specid="text">
<external-specification id="schema" document="schema.dsl" specid="schema">
</style-sheet>
