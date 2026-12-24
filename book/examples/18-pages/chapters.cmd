DAZZLE_FONTS= dazzle -t canvas -o chapters.json -d chapters.dsl xml.dcl almanac.xml && sh lines.sh chapters.json | grep -E "^page| 233 "
