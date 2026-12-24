(define (check-file)
  (create-file
    "check.py"
    (string-append
"# Makes one of every record of "(name-of (current-node))" and shows it.
"     (apply-to-records (lambda (node) (string-append
"from "(name-of node)" import "(name-of node)"
"     )))
"
print(\"The records of "(name-of (current-node))":\\n\")
"     (apply-to-records (lambda (node) (string-append
"print("(name-of node)"())
"     )))
)))
