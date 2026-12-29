#!/usr/bin/env bash
# tests/sgml/recorded/run.sh — an expected result is recorded from the
# original, never from the port.
#
#   tests/sgml/recorded/run.sh <onsgmls-binary>      (the port's)
#
# The corpus driver and the two matrix suites record what a program writes
# when they are asked to (`--bless`). Handed the port's own program they must
# refuse, with the status 2, and write nothing: tests/sgml/run.py, and
# tests/original.sh for the suites written in shell. Held here with the
# program the corpus is run with, and with a stand-in for the original (a
# script that names no program of the port), which must NOT be refused.
# The other way round: the few entries that hold what the port does on
# purpose (OWN=1 in the manifest) are left alone by --bless and recorded by
# --bless-own, which takes the port's program and no other.
# Nothing of the corpus is changed: a filter matches no entry, or the files
# of the entry are held against what they were.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
BIN="${1:?usage: tests/sgml/recorded/run.sh <onsgmls-binary>}"
PY=$(command -v python3 || command -v python) || { echo "recorded: FAIL (no python3)"; exit 1; }
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
fail=0
none='no-entry-has-this-name-*'

# 1. the driver refuses the port's program ...
"$PY" "$ROOT/tests/sgml/run.py" --bless --filter "$none" "$BIN" > "$W/port.out" 2> "$W/port.err"; rc=$?
if [ "$rc" != 2 ]; then echo "  run.py --bless with the port's program: status $rc, wanted 2"; fail=1; fi
grep -q "the port's own program" "$W/port.err" || { echo "  run.py --bless with the port's program: no word of why"; fail=1; }
if grep -q 'blessed' "$W/port.out"; then echo "  run.py --bless with the port's program went on"; fail=1; fi

# 2. ... and one that is started through a script (a Windows shell does)
printf '#!/bin/bash\nLFW_BIN=%s LFW_NAME="$0" exec %s "$@"\n' "$BIN" "$BIN" > "$W/front"
chmod +x "$W/front"
"$PY" "$ROOT/tests/sgml/run.py" --bless --filter "$none" "$W/front" > "$W/front.out" 2> "$W/front.err"; rc=$?
if [ "$rc" != 2 ]; then echo "  run.py --bless with a script around the port's program: status $rc, wanted 2"; fail=1; fi

# 3. a program that is not the port's is taken
printf '#!/bin/bash\nexit 0\n' > "$W/onsgmls"
chmod +x "$W/onsgmls"
"$PY" "$ROOT/tests/sgml/run.py" --bless --filter "$none" "$W/onsgmls" > "$W/other.out" 2> "$W/other.err"; rc=$?
if [ "$rc" != 0 ]; then echo "  run.py --bless with another program: status $rc, wanted 0"; cat "$W/other.err"; fail=1; fi
grep -q '^blessed 0 of 0 models' "$W/other.out" || { echo "  run.py --bless with another program did not come to its end"; fail=1; }

# 3b. an entry that is the port's own on purpose (OWN=1 in its manifest) is
#     left as it is by --bless, whatever program that is handed ...
own=synth-warn-unknown
before="$(cat "$ROOT/tests/sgml/corpus/$own"/expected.* | cksum)"
"$PY" "$ROOT/tests/sgml/run.py" --bless --filter "$own" "$W/onsgmls" > "$W/own.out" 2> "$W/own.err"; rc=$?
if [ "$rc" != 0 ]; then echo "  run.py --bless over an entry of the port's own: status $rc"; fail=1; fi
grep -q "^  kept $own " "$W/own.out" || { echo "  run.py --bless did not say it kept $own"; fail=1; }
grep -q '^blessed 0 of 0 models' "$W/own.out" || { echo "  run.py --bless recorded an entry of the port's own"; fail=1; }
[ "$(cat "$ROOT/tests/sgml/corpus/$own"/expected.* | cksum)" = "$before" ] || { echo "  run.py --bless wrote over $own"; fail=1; }
#     ... and --bless-own takes the port's program alone, and records nothing
#     but such entries (asked for one that is not: nothing is written)
"$PY" "$ROOT/tests/sgml/run.py" --bless-own --filter "$none" "$W/onsgmls" > "$W/ownref.out" 2> "$W/ownref.err"; rc=$?
if [ "$rc" != 2 ]; then echo "  run.py --bless-own with a program that is not the port's: status $rc, wanted 2"; fail=1; fi
basic="$(cat "$ROOT/tests/sgml/corpus/synth-basic"/expected.* | cksum)"
"$PY" "$ROOT/tests/sgml/run.py" --bless-own --filter 'synth-basic' "$BIN" > "$W/ownport.out" 2> "$W/ownport.err"; rc=$?
if [ "$rc" != 0 ]; then echo "  run.py --bless-own with the port's program: status $rc"; cat "$W/ownport.err"; fail=1; fi
grep -q '^blessed 0 of 0 models' "$W/ownport.out" || { echo "  run.py --bless-own recorded an entry that is not the port's own"; fail=1; }
[ "$(cat "$ROOT/tests/sgml/corpus/synth-basic"/expected.* | cksum)" = "$basic" ] || { echo "  run.py --bless-own wrote over synth-basic"; fail=1; }
#     a run against another program does not hold it against the port's own
"$PY" "$ROOT/tests/sgml/run.py" --filter "$own" "$W/onsgmls" > "$W/ownrun.out" 2>&1
grep -q "^  own $own: " "$W/ownrun.out" || { echo "  a run against another program compared it with the port's own result"; fail=1; }

# 4. replaying is what it was: the port's program is run, not refused
"$PY" "$ROOT/tests/sgml/run.py" --filter 'synth-basic' "$BIN" > "$W/replay.out" 2>&1; rc=$?
if [ "$rc" != 0 ]; then echo "  run.py without --bless: status $rc"; fail=1; fi

# 5. the same question in shell, for the matrix suites
# shellcheck disable=SC1091
. "$ROOT/tests/original.sh"
is_port "$BIN" || { echo "  is_port does not know the port's program"; fail=1; }
is_port "$W/front" || { echo "  is_port does not look into a script"; fail=1; }
if is_port "$W/onsgmls"; then echo "  is_port takes another program for the port's"; fail=1; fi
( refuse_port "$BIN" "recorded" ) 2> "$W/refuse.err"; rc=$?
if [ "$rc" != 2 ]; then echo "  refuse_port: status $rc, wanted 2"; fail=1; fi
( refuse_port "$W/onsgmls" "recorded" ) 2> /dev/null; rc=$?
if [ "$rc" != 0 ]; then echo "  refuse_port refused another program"; fail=1; fi
( "$ROOT/tests/sgml/coding/run.sh" --bless "$BIN" ) > "$W/coding.out" 2> "$W/coding.err"; rc=$?
if [ "$rc" != 2 ]; then echo "  tests/sgml/coding/run.sh --bless with the port's program: status $rc, wanted 2"; fail=1; fi

if [ "$fail" != 0 ]; then echo "recorded: FAIL"; exit 1; fi
echo "recorded: PASS (the port's program is refused as a recorder, and its own entries are recorded by it alone: 17 checks)"
