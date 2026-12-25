dazzle -t postscript -o notice.ps -d notice.dsl xml.dcl notice.xml; echo "status $?"; test -f notice.ps || echo "no notice.ps"
