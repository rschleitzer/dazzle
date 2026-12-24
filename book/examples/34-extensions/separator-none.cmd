DAZZLE_FONTS= dazzle -t canvas -V '(define rule-length 0pt)' -o none.json -d separator.dsl xml.dcl voyage.xml && sh lines.sh none.json | sed -n '9,13p'
