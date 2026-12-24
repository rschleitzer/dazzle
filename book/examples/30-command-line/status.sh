#!/bin/sh
# status.sh: the exit status of a run, backend by backend.
#   sound     a valid document, a stylesheet without errors
#   invalid   a document its document type does not allow
#   error     a stylesheet with an error in a rule
#   missing   a stylesheet file that is not there
#   absent    a document file that is not there
run() {
    dazzle -t $1 -o out.$1 -d $2 xml.dcl $3 > /dev/null 2>&1
    echo $?
}
printf '%-8s%-7s%-9s%-7s%-9s%s\n' type sound invalid error missing absent
for type in fot rtf tex mif html sgml xml pdf canvas; do
    printf '%-8s%-7s%-9s%-7s%-9s%s\n' $type \
        $(run $type page.dsl sound.xml) \
        $(run $type page.dsl bad.xml) \
        $(run $type broken.dsl sound.xml) \
        $(run $type nosuch.dsl sound.xml) \
        $(run $type page.dsl nosuch.xml)
done
rm -f out.*
