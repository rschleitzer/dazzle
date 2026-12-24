# fold.sh FILE: a page description for reading -- a new line behind
# every "]," and "}," and between "[[", and nothing else changed
awk '{ gsub(/\],/, "],\n"); gsub(/\},/, "},\n"); gsub(/\[\[/, "[\n[")
       print }' "$1"
