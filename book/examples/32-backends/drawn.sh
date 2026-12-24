#!/bin/sh
# drawn.sh FILE: what a page description draws, an operation a line --
# its kind, where it stands in whole points from the left and from the
# top, and for text the size and the characters.
sed -E 's/\{"width":/[&/g' "$1" | tr '[' '\n' | sed -E -n \
  -e 's/.*\{"width":[0-9]+,"height":[0-9]+,"ops":$/page/p' \
  -e 's/^"text",([0-9]+)[0-9]{3},([0-9]+)[0-9]{3},[0-9]+,([0-9]+)[0-9]{3},"[^"]*","([^"]*)".*/text \1 \2 \3pt \4/p' \
  -e 's/^"(line|rect|link|image)",([0-9]+)[0-9]{3},([0-9]+)[0-9]{3}.*/\1 \2 \3/p'
