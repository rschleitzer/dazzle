(define (record-file)
  (create-file
    (string-append
      (name-of (current-node))
      ".py")
    (string-append
"# A record of "(name-of (parent (current-node)))". Do not edit.
from dataclasses import dataclass
"     (apply-to-ref-fields (lambda (node) (string-append
"from "(name-of-link node)" import "(name-of-link node)"
"     )))
"

@dataclass
class "(name-of (current-node))":
"     (apply-to-fields (lambda (node) (string-append
"    "(name-of node)": "(type-of node)" = None
"     )))
      (apply-to-lists (lambda (node) (string-append
"    "(name-of node)": list[\"Order\"] = field(default_factory=list)
"     )))
)))
