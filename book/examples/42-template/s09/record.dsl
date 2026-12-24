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
      (apply-to-fields field-line))))

(define field-line
  (lambda (node)
    (string-append
"    "(name-of node)": "(type-of node)" = None
")))
