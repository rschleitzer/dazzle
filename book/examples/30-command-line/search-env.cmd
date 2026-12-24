SGML_SEARCH_PATH=dtd dazzle -t sgml -d plain.dsl xml.dcl letter.xml 2>&1 | sed 's|:.*/|:.../|'; echo
