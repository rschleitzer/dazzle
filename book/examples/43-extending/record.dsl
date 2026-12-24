(define (record-file)
  (create-file
    (string-append
      (name-of (current-node))
      ".py")
    (string-append
"# A record of "(name-of (parent (current-node)))". Do not edit.
from dataclasses import dataclass"
      (if (has-lists? (current-node)) ", field" "")
"
"     (apply-to-ref-fields (lambda (node) (string-append
"from "(name-of-link node)" import "(name-of-link node)"
"     )))
"

@dataclass
class "(name-of (current-node))":
"     (apply-to-fields (lambda (node) (string-append
"    "(name-of node)": "(type-of node)" = None
"     )))
      (apply-to-lists (lambda (node)
        (let ((record (parent
                        (element-with-id
                          (attribute-string "of" node)))))
          (string-append
"    "(name-of node)": list[\""(name-of record)"\"]"
" = field(default_factory=list)
"     ))))
)))
