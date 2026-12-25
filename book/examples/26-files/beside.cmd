dazzle -t sgml-html -d beside.dsl xml.dcl shop.xml && find site -type f | sort && cmp fig/records.svg site/fig/records.svg && echo "the same bytes"
