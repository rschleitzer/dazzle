DAZZLE_FONTS= dazzle -t canvas --origins -o draft.json -d draft.dsl xml.dcl draft.xml && sh fold.sh draft.json | sed -n '/"lines"/,/"by"/p' 
