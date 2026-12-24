HOME=$PWD/home dazzle -t sgml -d full.dsl xml.dcl note.xml && mkdir engine && cp home/.cache/dazzle/*/* engine && rm -r home && ls engine
