dazzle -t pdf -o a.pdf -d addresses.dsl xml.dcl handbook.xml; grep -aoE '/Dest /[^ ]*|/URI \([^)]*\)' a.pdf
