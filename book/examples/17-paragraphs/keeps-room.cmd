DAZZLE_FONTS= dazzle -t canvas -o room.json -d keeps-room.dsl xml.dcl log.xml && sh lines.sh room.json | sed -n "1,9p"
