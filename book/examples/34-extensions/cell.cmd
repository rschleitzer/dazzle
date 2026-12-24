DAZZLE_FONTS= dazzle -t canvas -o cell.json -d cell.dsl xml.dcl voyage.xml && sh lines.sh cell.json | sed -n "1,18p"
