(define (record-file)
  (create-file
    (string-append
      "shop.generated/"
      (name-of (current-node))
      ".py")
    (string-append
"# A record of shop. Do not edit.
from dataclasses import dataclass


@dataclass
class "(name-of (current-node))":
"     (apply-to-fields (lambda (node) (string-append
"    "(name-of node)": "(type-of node)" = None
"     )))
)))
