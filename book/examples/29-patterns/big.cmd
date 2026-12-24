sh big.sh 1000 > big.xml && dazzle -t sgml -V output=big -d generate.dsl xml.dcl big.xml && wc -l big/big.ts big/big.sql | sed "s/^ *//" && rm -r big big.xml
