#!/bin/sh
# ruled.sh FILE: the lines and the rectangles of a page description, an
# operation a line, in whole points from the left and from the top of the
# page -- a line from where to where and of which thickness, that in
# thousandths of a point, a rectangle with its width and its height.
sed -E 's/\{"width":/[&/g' "$1" | tr '[' '\n' | sed -E -n \
  -e 's/.*\{"width":[0-9]+,"height":[0-9]+,"ops":$/page/p' \
  -e 's/^"line",([0-9]+)[0-9]{3},([0-9]+)[0-9]{3},([0-9]+)[0-9]{3},([0-9]+)[0-9]{3},([0-9]+).*/line \1 \2 to \3 \4 of \5/p' \
  -e 's/^"rect",([0-9]+)[0-9]{3},([0-9]+)[0-9]{3},([0-9]+)[0-9]{3},([0-9]+)[0-9]{3}.*/rect \1 \2 size \3 \4/p'
