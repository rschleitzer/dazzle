DAZZLE_FONTS= dazzle -t canvas -o ruled.json -d parts.dsl xml.dcl stores.xml && sh ruled.sh ruled.json | awk '$1 == "page" || ($3 == $6 && $8 == 1500)' 
