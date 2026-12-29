<!doctype style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification id=main>
; names1 - names beyond U+00FF, asked every way a stylesheet names a thing:
; a rule's element name, a qualified pattern, gi, an attribute by its name,
; an ID, the named node lists of the grove, select-elements, ancestor, an
; entity. The document is XML, read with the declaration for XML, which
; folds no name; names2 is the same over a declaration that folds.
; Every value is what the C++ original writes.
(declare-flow-object-class fi
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(define nl "
")
(define (out s) (make fi data: (string-append s nl)))
(define (strf v) (if (string? v) v "#f"))
(define (numf v) (if (number? v) (number->string v) "#f"))
(define (gis nl)
  (if (node-list-empty? nl) ""
      (string-append (strf (gi (node-list-first nl))) " "
                     (gis (node-list-rest nl)))))
(define (said tag)
  (make sequence
    (out (string-append tag " gi=" (strf (gi (current-node)))
                        " id=" (strf (id (current-node)))
                        " parent=" (strf (gi (parent (current-node))))
                        " child-number=" (numf (child-number (current-node)))))
    (process-children)))

(element книга
  (make sequence
    (out (string-append "book gi=" (gi (current-node))
                        " язык=" (strf (attribute-string "язык"))
                        " вид=" (strf (attribute-string "вид"))
                        " ВИД=" (strf (attribute-string "ВИД"))))
    (out (string-append "book children: " (gis (children (current-node)))))
    (out (string-append "book chapters: "
                        (gis (select-elements (children (current-node)) "глава"))
                        "| "
                        (gis (select-elements (children (current-node)) "章"))))
    (out (string-append "book by id ω: "
                        (gis (element-with-id "ω" (current-node)))))
    (out (string-append "book by id 第二: "
                        (gis (element-with-id "第二" (current-node)))))
    (out (string-append "book by id Ω: "
                        (gis (element-with-id "Ω" (current-node)))))
    (out (string-append "entity 絵: "
                        (strf (entity-system-id "絵"))
                        " notation " (strf (entity-notation "絵"))
                        " text " (strf (entity-text "текст"))))
    (out (string-append "element types: "
                        (strf (node-property 'gi
                                (named-node "заглавие"
                                  (node-property 'element-types
                                    (node-property 'governing-doctype
                                      (node-property 'grove-root (current-node)))))))))
    (process-children)))
(element заглавие (said "title"))
(element (заглавие Ωmega)
  (make sequence
    (out (string-append "omega in title gi=" (gi (current-node))
                        " λ=" (strf (attribute-string "λ"))
                        " ancestor=" (strf (gi (ancestor "книга")))
                        " have-ancestor=" (if (have-ancestor? "заглавие") "YES" "NO")))
    (process-children)))
(element Ωmega (out "omega outside a title"))
(element глава (said "chapter"))
(element 章 (said "chapter-2"))
(element ссылка
  (out (string-append "link to " (strf (attribute-string "на"))
                      " which is " (gis (element-with-id (attribute-string "на"))))))
(element 図
  (out (string-append "figure " (strf (attribute-string "файл"))
                      " system-id " (strf (entity-system-id (attribute-string "файл"))))))
(element größe (said "size"))
(default (said "DEFAULT"))
</style-specification>
</style-sheet>
