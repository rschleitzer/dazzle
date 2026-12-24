test -z "$(dazzle -t sgml -d check.dsl xml.dcl wrong.xml)" && echo "generating" || echo "the model has problems"
