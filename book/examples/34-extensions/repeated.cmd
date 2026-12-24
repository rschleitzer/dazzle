DAZZLE_FONTS= dazzle -t canvas -o head.json -d head.dsl xml.dcl voyage.xml && sh lines.sh head.json | grep -e page -e "The crossing$" -e "As told"
