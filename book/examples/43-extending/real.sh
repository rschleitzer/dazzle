# real.sh GENERATOR MODEL: generate into the directory itself, not beside it
dazzle -t sgml -V '(define generated-extension "")' \
  -d $1/generate.dsl xml.dcl $2
