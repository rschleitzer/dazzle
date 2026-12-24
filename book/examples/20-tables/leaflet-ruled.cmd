DAZZLE_FONTS= dazzle -t canvas -o leaflet.json -d leaflet.dsl xml.dcl garden.xml && sh ruled.sh leaflet.json | awk '$1 == "page" || ($3 == $6 && $8 == 1000)' 
