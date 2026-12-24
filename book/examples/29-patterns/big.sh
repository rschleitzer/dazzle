#!/bin/sh
# big.sh RECORDS: writes a schema of that many records, twelve fields each.
awk -v n="$1" 'BEGIN {
  print "<?xml version=\"1.0\"?>"
  print "<!DOCTYPE schema SYSTEM \"schema.dtd\">"
  print "<schema name=\"big\">"
  print "  <enum name=\"colour\">"
  print "    <value name=\"red\"/>"
  print "    <value name=\"green\"/>"
  print "  </enum>"
  for (r = 1; r <= n; r++) {
    print "  <record name=\"thing_" r "\">"
    print "    <doc>The thing number " r ".</doc>"
    for (f = 1; f <= 10; f++)
      print "    <field name=\"some_value_" f "\" type=\"integer\" default=\"" f "\"/>"
    print "    <field name=\"colour\" type=\"enum\" of=\"colour\" required=\"yes\"/>"
    if (r > 1)
      print "    <field name=\"previous\" type=\"ref\" of=\"thing_" (r - 1) "\"/>"
    print "  </record>"
  }
  print "</schema>"
}'
