(define (script-file)
  (create-file
    "show.sh"
    (string-append
"#!/bin/sh
# Shows one of every record of "(name-of (current-node))".
echo \"The generated code of "(name-of (current-node))" runs.\"
python3 -B check.py
")))
