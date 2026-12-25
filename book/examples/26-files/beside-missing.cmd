rm -rf site; dazzle -t sgml-html -V picture=fig/none.svg -d beside.dsl xml.dcl shop.xml; echo "status $?"; find site -type f | sort
