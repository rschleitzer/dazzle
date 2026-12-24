dazzle -t sgml -V output=actual -d generate.dsl xml.dcl shop.xml && diff -r approved actual && echo "as approved"
