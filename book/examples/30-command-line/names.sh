#!/bin/sh
# names.sh: the file each backend writes when no -o names one.
for type in fot rtf tex mif html pdf canvas; do
    dazzle -t $type -c system.cat -d page.dsl xml.dcl letter.xml
    echo "$type: $(ls | grep '^letter\.' | grep -v '^letter\.xml$' | tr '\n' ' ')"
    rm -f $(ls | grep '^letter\.' | grep -v '^letter\.xml$')
done
