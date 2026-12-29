HOME="$PWD/home" dazzle -t sgml -d count.dsl xml.dcl card.xml > /dev/null 2>&1; (cd home && find . -type f | sort | sed 's/dsssl-[0-9a-f]*/dsssl-NUMBER/'); rm -r home
