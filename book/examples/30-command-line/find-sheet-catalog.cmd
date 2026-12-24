mkdir kept && cp plain.dsl kept/ && echo 'SGMLDECL "../xml.dcl"' > kept/catalog && dazzle -t sgml -d kept/plain.dsl letters/ada.xml 2>&1 | sed 's|:.*/|:.../|' | head -n 3; rm -r kept
