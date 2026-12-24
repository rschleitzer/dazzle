dazzle -t sgml -c declared.cat -d plain.dsl letter.xml 2>&1 | sed 's|:.*/|:.../|' | head -3
