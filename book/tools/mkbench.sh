#!/bin/bash
# mkbench.sh <chapter-dir-name> <name> [document] : the expressions on stdin (indented by 4) become
# book/examples/<dir>/<name>.dsl; definitions from DEFS (env) go between the workbench and the rule
dir="$(cd "$(dirname "$0")/.." && pwd)/examples/$1"; name=$2; doc=${3:-empty.xml}
mkdir -p "$dir"
{
cat <<'HEAD'
<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">

;; The workbench: (try ...) reports the value of each of its arguments.
(define debug
  (external-procedure "UNREGISTERED::James Clark//Procedure::debug"))
(define (try #!rest values)
  (let loop ((rest values))
    (if (null? rest)
        (empty-sosofo)
        (let ((shown (debug (car rest))))
          (loop (cdr rest))))))

HEAD
if [ -n "$DEFS" ]; then printf '%s\n\n' "$DEFS"; fi
echo "(${RULE:-root}"
echo "  (try"
body=$(cat)
printf '%s))\n' "$body"
} > "$dir/$name.dsl"
if [ "$doc" = empty.xml ] && [ ! -f "$dir/empty.xml" ]; then cat > "$dir/empty.xml" <<'DOC'
<?xml version="1.0"?>
<!DOCTYPE empty [
  <!ELEMENT empty EMPTY>
]>
<empty/>
DOC
fi
echo "dazzle -t sgml -d $name.dsl xml.dcl $doc" > "$dir/$name.cmd"
