<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class empty-element
  "UNREGISTERED::James Clark//Flow Object Class::empty-element")
(declare-flow-object-class document-type
  "UNREGISTERED::James Clark//Flow Object Class::document-type")

(define (title-of node)
  (node-list-first (select-elements (children node) "title")))

(mode plain
  (element title (process-children)))

(element cookbook
  (sosofo-append
    (make document-type
      name: "html"
      public-id: "-//W3C//DTD HTML 4.01//EN")
    (make element gi: "html"
      (make element gi: "head"
        (make element gi: "title"
          (with-mode plain (process-matching-children "title"))))
      (make element gi: "body"
        (process-children)))))

(element title
  (make element gi: "h1" (process-children)))

(element recipe
  (make element gi: "div"
    attributes: (list (list "id" (id))
                      (list "class" (attribute-string "course")))
    (process-children)))

(element (recipe title)
  (make element gi: "h2" (process-children)))

(element intro
  (make element gi: "p" (process-children)))

(element ingredients
  (make element gi: "ul" (process-children)))

(element item
  (make element gi: "li" (process-children)))

(element steps
  (make element gi: "ol" (process-children)))

(element step
  (make element gi: "li" (process-children)))

(element note
  (sosofo-append
    (make empty-element gi: "hr")
    (make element gi: "p"
      attributes: '(("class" "note"))
      (process-children))))

(element em
  (make element (process-children)))

(element see
  (let ((target (element-with-id (attribute-string "ref"))))
    (make element gi: "a"
      attributes: (list (list "href" (string-append "#" (id target))))
      (with-mode plain (process-node-list (title-of target))))))
