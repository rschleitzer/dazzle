(define (record-file)
  (create-file
    (string-append
      "shop.generated/"
      (attribute-string "name" (current-node))
      ".py")
    (string-append
"# A record of shop. Do not edit.
from dataclasses import dataclass


@dataclass
class "(attribute-string "name" (current-node))":
"
      (apply
        string-append
        (map
          field-line
          (node-list->list
            (children (current-node)))))
"")))

(define (field-line node)
  (string-append
"    "(name-of node)": "(type-of node)" = None
"))
