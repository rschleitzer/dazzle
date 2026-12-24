#!/bin/sh
# generate.sh MODEL: checks a schema and, if it is sound, generates
# from it. The status says whether there are generated files to use.

model=$1

# Whatever happens next, the files of the last run are gone.
rm -rf generated

# 1. The document type: the parser's status.
dazzle -t sgml -d nothing.dsl xml.dcl "$model" || exit 1

# 2. The rules beyond the document type: a sound model gives no line.
problems=$(dazzle -t sgml -d check.dsl xml.dcl "$model")
if [ -n "$problems" ]; then
    echo "$problems" >&2
    exit 1
fi

# 3. The generator. A message of any kind means that its files are
#    not to be trusted.
messages=$(dazzle -t sgml -d generate.dsl xml.dcl "$model" 2>&1)
if [ -n "$messages" ]; then
    echo "$messages" >&2
    rm -rf generated
    exit 1
fi
