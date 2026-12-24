DAZZLE_FONTS= dazzle -t canvas -o separator.json -d separator.dsl xml.dcl voyage.xml && grep -o '\["line",[^]]*\]' separator.json
