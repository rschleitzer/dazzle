DAZZLE_FONTS= dazzle -t canvas -o area.json -d area.dsl xml.dcl voyage.xml && sh lines.sh area.json | sed -n "1,13p"
