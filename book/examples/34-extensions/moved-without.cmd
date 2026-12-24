sed 's/<note>.*<\/note>//' tight.xml > loose.xml && DAZZLE_FONTS= dazzle -t canvas -o loose.json -d voyage.dsl xml.dcl loose.xml && sh lines.sh loose.json | tail -n 4
