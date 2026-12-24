DAZZLE_FONTS= dazzle -t canvas -o two.json -d two.dsl xml.dcl almanac.xml && sh lines.sh two.json | sed -n "/The Lights/,\$p"
