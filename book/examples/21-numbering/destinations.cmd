dazzle -t pdf -o h.pdf -d handbook.dsl xml.dcl handbook.xml; grep -ao '/Dest /[a-z]* ' h.pdf | sort -u
