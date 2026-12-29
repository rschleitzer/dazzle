#!/usr/bin/env bash
# tests/original.sh — is a program the original's, or the port's own?
#
#   . tests/original.sh
#   refuse_port <program> <who asks>
#
# An expected result of a suite that compares with the original is written by
# the original's program (OpenSP's onsgmls, OpenJade's engine), never by the
# port: a result the port wrote says only that the port does what the port
# does. The two are told apart by what they are made of, not by what they
# print -- both say `"OpenSP" version "1.5.2"`: a program built with Scaly
# carries the name of a variable its runtime reads, SCALY_POISON, and the
# original has no reason to. A script (the front end a Windows shell starts
# the port through) is asked for the programs it names.
#
# refuse_port ends the shell with status 2 and a line on the standard error
# where the program is the port's; tests/sgml/run.py has the same check for
# its own --bless.

is_port() {
  local program="$1" word
  [ -f "$program" ] || return 1
  if LC_ALL=C grep -a -q 'SCALY_POISON' "$program"; then return 0; fi
  if [ "$(LC_ALL=C head -c 2 "$program" 2>/dev/null)" = '#!' ]; then
    for word in $(LC_ALL=C tr -s '="\047 \t' '\n\n\n\n\n' < "$program"); do
      if [ "$word" != "$program" ] && [ -f "$word" ] && LC_ALL=C grep -a -q 'SCALY_POISON' "$word"; then
        return 0
      fi
    done
  fi
  return 1
}

refuse_port() {
  if is_port "$1"; then
    echo "$2: $1 is the port's own program -- an expected result is recorded from the original (the C++ under upstream/, built and installed), never from the port" >&2
    exit 2
  fi
}
