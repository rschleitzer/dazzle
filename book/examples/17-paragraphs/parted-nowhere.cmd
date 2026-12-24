DAZZLE_FONTS= dazzle -t canvas -o nowhere.json -d parted.dsl xml.dcl narrow.xml; echo "status $?"; sh lines.sh nowhere.json | sed -n "8,13p"
