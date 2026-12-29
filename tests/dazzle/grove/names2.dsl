<!doctype style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">
<style-sheet>
<style-specification id=main>
; names2 - names beyond U+00FF under a declaration that FOLDS them: Greek and
; Cyrillic small letters are declared with their capitals (LCNMSTRT,
; UCNMSTRT) and NAMECASE GENERAL is YES. The grove has the names in capitals;
; a pattern, a name asked of a named node list and an ID are folded the same
; way before they are compared. Every value is what the C++ original writes.
(declare-flow-object-class fi
  "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")
(define nl "
")
(define (out s) (make fi data: (string-append s nl)))
(define (strf v) (if (string? v) v "#f"))
(define (gis nl)
  (if (node-list-empty? nl) ""
      (string-append (strf (gi (node-list-first nl))) " "
                     (gis (node-list-rest nl)))))

(element книга
  (make sequence
    (out (string-append "book gi=" (gi (current-node))))
    (out (string-append "chapters small: "
                        (gis (select-elements (children (current-node)) "глава"))))
    (out (string-append "chapters capital: "
                        (gis (select-elements (children (current-node)) "ГЛАВА"))))
    (out (string-append "by id small: " (gis (element-with-id "первая"))))
    (out (string-append "by id mixed: " (gis (element-with-id "Вторая"))))
    (out (string-append "general name: "
                        (general-name-normalize "πункт-λ" (current-node))))
    (process-children)))
(element Глава
  (make sequence
    (out (string-append "chapter gi=" (gi (current-node))
                        " имя=" (strf (attribute-string "имя"))
                        " ИМЯ=" (strf (attribute-string "ИМЯ"))
                        " вид=" (strf (attribute-string "Вид"))
                        " на=" (strf (attribute-string "на"))
                        " ancestor=" (strf (gi (ancestor "Книга")))))
    (process-children)))
(element (глава πУНКТ)
  (make sequence
    (out (string-append "item gi=" (gi (current-node))
                        " in=" (if (have-ancestor? "глава") "chapter" "nothing")))
    (process-children)))
(element λ (out (string-append "lambda gi=" (gi (current-node)))))
</style-specification>
</style-sheet>
