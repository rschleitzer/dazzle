#!/bin/sh
# lines.sh FILE: the text of a page description line by line -- where a
# line begins, in whole points from the left and from the top of the page,
# and its words. Whatever else is drawn is named with its place.
sed -E 's/\{"width":/[&/g' "$1" | tr '[' '\n' | sed -E -n \
  -e 's/.*\{"width":[0-9]+,"height":[0-9]+,"ops":$/page/p' \
  -e 's/^"text",([0-9]+)[0-9]{3},([0-9]+)[0-9]{3},[0-9]+,[0-9]+,"[^"]*","([^"]*)".*/text \1 \2 \3/p' \
  -e 's/^"(line|rect|link|image)",([0-9]+)[0-9]{3},([0-9]+)[0-9]{3}.*/\1 \2 \3/p' |
awk '
  function flush() { if (line != "") print line; line = ""; y = "" }
  $1 != "text" { flush(); print; next }
  $3 != y      { flush(); y = $3; line = sprintf("%4d %4d  %s", $2, $3, $4); next }
               { line = line " " $4 }
  END          { flush() }'
