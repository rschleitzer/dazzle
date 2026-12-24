<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The workbench: (try ...) reports the value of each of its arguments.
(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))
(define (try #!rest values)
  (let loop ((rest values))
    (if (null? rest)
        (empty-sosofo)
        (let ((shown (debug (car rest))))
          (loop (cdr rest))))))

;; The sample document, by hand.
(define (doc)   (node-property 'document-element (current-node)))
(define (sec1)  (node-list-first (select-elements (children (doc)) "sec")))
(define (p1)    (node-list-first (select-elements (children (sec1)) "p")))
(define (class node) (node-property 'class-name node))
(define (classes nl) (map class (node-list->list nl)))

;; Its document type and what that declares.
(define (dtd)   (node-property 'governing-doctype (current-node)))
(define (element-type name)
  (named-node name (node-property 'element-types (dtd))))
(define (entity name)
  (named-node name (node-property 'general-entities (dtd))))

(root
  (try
    (class (current-node))
    (classes (node-property 'prolog (current-node)))
    (class (doc))
    (classes (children (p1)))
    (classes (attributes (p1)))
    (classes (node-property 'value (node-list-first (attributes (p1)))))
    (class (dtd))
    (class (element-type "sec"))
    (class (node-property 'model-group (element-type "sec")))
    (classes (node-property 'content-tokens
                            (node-property 'model-group (element-type "sec"))))
    (classes (node-property 'attribute-defs (element-type "p")))
    (class (entity "logo"))
    (class (node-property 'external-id (entity "logo")))
    (class (node-property 'notation (entity "logo")))
    (class (node-property 'sgml-constants (current-node)))
    (node-property 'subnode-property-names (doc))
    (node-property 'children-property-name (doc))
    (node-property 'origin-to-subnode-rel-property-name (p1))))
