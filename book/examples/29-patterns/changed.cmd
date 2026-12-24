dazzle -t sgml -V output=actual-phone -d generate.dsl xml.dcl shop-phone.xml && diff -r approved actual-phone; echo "status $?"
