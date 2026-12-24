DAZZLE_FONTS= dazzle -t canvas -o in-columns.json -d in-columns.dsl xml.dcl voyage.xml && sh lines.sh in-columns.json | sed -n "1,21p"
