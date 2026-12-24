DAZZLE_FONTS= dazzle -t canvas -o parts.json -d parts.dsl xml.dcl stores.xml && sh lines.sh parts.json | grep -v "^line"
