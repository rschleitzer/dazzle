DAZZLE_FONTS= dazzle -t canvas -o port.json -d port.dsl xml.dcl voyage.xml && sh lines.sh port.json | sed -n "1,13p"
