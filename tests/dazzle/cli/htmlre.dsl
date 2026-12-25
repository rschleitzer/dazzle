(declare-flow-object-class element
  "UNREGISTERED::James Clark//Flow Object Class::element")
(declare-flow-object-class empty-element
  "UNREGISTERED::James Clark//Flow Object Class::empty-element")
(root (process-children))
(element suite
  (make element gi: "div" attributes: '(("class" "a") ("id" "b"))
    (make element gi: "pre"
      (literal "
first <line>
last
"))
    (make empty-element gi: "br" attributes: '(("class" "c")))
    (make element gi: "p"
      (literal "one
")
      (make element gi: "em" (literal "
two"))
      (literal "
three"))))
