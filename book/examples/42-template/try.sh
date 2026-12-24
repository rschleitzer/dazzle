# try.sh GENERATOR [MODEL]: generate with the generator in that directory,
# and say which files are not what the reference has
rm -rf shop.generated
mkdir shop.generated
dazzle -t sgml -d $1/generate.dsl xml.dcl ${2:-shop.xml}
diff -r -q shop shop.generated && echo "No difference."
