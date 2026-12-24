dazzle -f sheet.txt -t sgml -c system.cat -d trace.dsl xml.dcl letter.xml; echo; test -s sheet.txt || echo "sheet.txt is empty"
