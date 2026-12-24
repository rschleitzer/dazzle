# used.sh FILE: the number of the font and the text of every text
# operation of a page description
tr '[' '\n' < "$1" | grep '^"text"' | cut -d, -f4,7
