dazzle -t rtf -o backend.rtf -d backend.dsl xml.dcl quay.xml && grep -o 'cols[x0-9]*' backend.rtf && grep -o 's1.\{0,24\}At the quay' backend.rtf
