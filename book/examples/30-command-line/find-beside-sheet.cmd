cp plain.dsl letters/own.dsl && dazzle -t sgml -d letters/own.dsl letters/ada.xml 2>&1 | sed 's|:.*/|:.../|' | head -n 3; rm letters/own.dsl
