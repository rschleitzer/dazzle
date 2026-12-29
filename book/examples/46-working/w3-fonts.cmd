mkdir none; SP_ENCODING=utf-8 DAZZLE_FONTS=none dazzle -t pdf -o greeting.pdf -d count.dsl xml.dcl greeting.xml; LC_ALL=C grep -a -o '/BaseFont */[A-Za-z0-9+-]*' greeting.pdf | sort -u; rmdir none
