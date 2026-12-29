#!/usr/bin/env bash
# tests/dazzle/cli/run.sh — smoke test for the dazzle DSSSL-transform CLI.
#
#   tests/dazzle/cli/run.sh [scalyc-binary]
#
# Builds the CLI (tests/dazzle/build-cli.sh) and runs it over a fixture
# document + stylesheet, diffing the transform output against a golden. Guards
# the full end-to-end pipeline: doc -> opensp parse -> Grove -> DSSSL parse ->
# construction rules -> `make` flow objects -> TransformFOTBuilder -> stdout.

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
cd "$ROOT"
# shellcheck disable=SC1091
. tests/toolchain.sh "${1:-}" || exit 2
set -u

OUT="$(mktemp -d)/dazzle"
trap 'rm -rf "$(dirname "$OUT")"' EXIT

if ! tests/dazzle/build-cli.sh "$OUT" > "$OUT.build.log" 2>&1; then
  echo "dazzle-cli: FAIL (build)"; tail -8 "$OUT.build.log"; exit 1
fi

got="$("$OUT" -t sgml -d "$HERE/map.dsl" "$HERE/doc.sgml")"
rc=$?
want="$(cat "$HERE/expected.sgml")"
if [ "$rc" -ne 0 ] || [ "$got" != "$want" ]; then
  echo "dazzle-cli: FAIL (rc=$rc)"
  echo "  want: $(printf '%s' "$want" | cat -v)"
  echo "  got:  $(printf '%s' "$got" | cat -v)"
  exit 1
fi

# builtins.dsl prolog: map + node-list->list + apply + attribute-string. Guards
# install_builtins() (the DSSSL Scheme prolog load) end to end. SCALY_HOME is
# set so the prolog resolves regardless of cwd.
got2="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/ids.dsl" "$HERE/suite.sgml")"
rc2=$?
want2="$(cat "$HERE/ids.expected")"
if [ "$rc2" -ne 0 ] || [ "$got2" != "$want2" ]; then
  echo "dazzle-cli: FAIL builtins (rc=$rc2)"
  echo "  want: $(printf '%s' "$want2" | cat -v)"
  echo "  got:  $(printf '%s' "$got2" | cat -v)"
  exit 1
fi

# full DSSSL style-sheet SGML wrapper (<!DOCTYPE STYLE-SHEET> + <STYLE-SPECIFICATION>
# + CDATA body) routed through DssslSpecEventHandler (the -d spec reader). Same
# stylesheet body as ids.dsl, so same golden. The inline subset declares the
# DSSSL architecture the way dsssl/style-sheet.dtd does (ArcBase PI + notation +
# ArcDTD support attributes) — that is what loadDoc's gotArc_ gate requires.
got3="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/wrapped.dsl" "$HERE/suite.sgml" 2>"$OUT.arcerr")"
rc3=$?
want3="$(cat "$HERE/wrapped.expected")"
err3="$(cat "$OUT.arcerr")"
if [ "$rc3" -ne 0 ] || [ "$got3" != "$want3" ] || [ -n "$err3" ]; then
  echo "dazzle-cli: FAIL wrapped-spec (rc=$rc3, err: $err3)"
  echo "  want: $(printf '%s' "$want3" | cat -v)"
  echo "  got:  $(printf '%s' "$got3" | cat -v)"
  exit 1
fi

# ...the same stylesheet MINUS the ArcBase PI: declaring the DSSSL notation does
# NOT declare the architecture as a base architecture, so the spec reader reports
# specNotArc -- the message both reference binaries give, and the too-lenient
# notation-only gate this pins used to load the rules. ★What follows the
# message is the program's own since 2026-12-25: a file that holds no DSSSL
# specification is not processed with no rules (the reference: the
# document's text, `abc`, status 0); the run ends with 1 and writes nothing.
got3b="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/notarc.dsl" "$HERE/suite.sgml" 2>"$OUT.arcerr")"
rc3b=$?
err3b="$(sed "s|^$OUT|PROG|" "$OUT.arcerr")"
if [ "$rc3b" -ne 1 ] || [ -n "$got3b" ] \
   || [ "$err3b" != 'PROG:E: specification document does not have the DSSSL architecture as a base architecture' ]; then
  echo "dazzle-cli: FAIL notarc-spec (rc=$rc3b, err: $err3b)"
  echo "  got:  $(printf '%s' "$got3b" | cat -v)"
  exit 1
fi

# style-sheet DTD by PUBLIC id (no inline subset) -> forces catalog resolution
# of the shipped dsssl/style-sheet.dtd (STYLE-SHEET forms + DSSSL arch notation).
got4="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/public.dsl" "$HERE/suite.sgml")"
rc4=$?
want4="$(cat "$HERE/public.expected")"
if [ "$rc4" -ne 0 ] || [ "$got4" != "$want4" ]; then
  echo "dazzle-cli: FAIL public-dtd (rc=$rc4)"
  echo "  want: $(printf '%s' "$want4" | cat -v)"
  echo "  got:  $(printf '%s' "$got4" | cat -v)"
  exit 1
fi

# multiline character-data literal: the RE state machine must keep interior
# record-ends as newlines (the bug dropped the first, emitted &#13; for the next).
got5="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/re.dsl" "$HERE/suite.sgml")"
rc5=$?
want5="$(cat "$HERE/re.expected")"
if [ "$rc5" -ne 0 ] || [ "$got5" != "$want5" ]; then
  echo "dazzle-cli: FAIL re-statemachine (rc=$rc5)"
  echo "  want: $(printf '%s' "$want5" | cat -v)"
  echo "  got:  $(printf '%s' "$got5" | cat -v)"
  exit 1
fi

# sibling/axis primitives from the reproduction sweep: children over a
# multi-node list, id, node-list-reverse, node-list=?, first-sibling?,
# last-sibling?, child-number, node-list-map.
got6="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/axis.dsl" "$HERE/axis.sgml")"
rc6=$?
want6="$(cat "$HERE/axis.expected")"
if [ "$rc6" -ne 0 ] || [ "$got6" != "$want6" ]; then
  echo "dazzle-cli: FAIL axis-primitives (rc=$rc6)"
  echo "  want: $(printf '%s' "$want6" | cat -v)"
  echo "  got:  $(printf '%s' "$got6" | cat -v)"
  exit 1
fi

# (data nl) over a MULTI-node list concatenates every member's data
# (module sweep: multi-<return> sprocs were truncated to the first).
got7="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/data.dsl" "$HERE/axis.sgml")"
rc7=$?
want7="$(cat "$HERE/data.expected")"
if [ "$rc7" -ne 0 ] || [ "$got7" != "$want7" ]; then
  echo "dazzle-cli: FAIL data-multinode (rc=$rc7)"
  echo "  want: $(printf '%s' "$want7" | cat -v)"
  echo "  got:  $(printf '%s' "$got7" | cat -v)"
  exit 1
fi

# entity FO whose output file cannot be created: reference reports
# cannotOpenOutputError on stderr, the content falls through to stdout
# (the module sweep ran against un-created output dirs). ★The status is 1
# since 2026-12-25 -- a file that was asked for and not written is an error
# of the run; the reference's stays 0.
got8="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/entityfall.dsl" "$HERE/axis.sgml" 2>"$OUT.eferr")"
rc8=$?
if [ "$rc8" -ne 1 ] || [ "$got8" != "FALLBACK" ] \
   || ! grep -qF ':E: cannot open output file "no_such_dir/out.txt" (No such file or directory)' "$OUT.eferr"; then
  echo "dazzle-cli: FAIL entity-open-fallback (rc=$rc8)"
  echo "  got:  $(printf '%s' "$got8" | cat -v)"
  echo "  err:  $(cat "$OUT.eferr")"
  exit 1
fi

# forward-declared flow-object class (declare-flow-object-class AFTER the make
# that uses it — cql.dsl loads fodeclare.scm last; MakeExpression resolves at
# compile) + node-property with keyword args (tree-root/grove-root/default:).
# Golden validated against the reference dazzle.
got9="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/focfwd.dsl" "$HERE/axis.sgml")"
rc9=$?
want9="$(cat "$HERE/focfwd.expected")"
if [ "$rc9" -ne 0 ] || [ "$got9" != "$want9" ]; then
  echo "dazzle-cli: FAIL foc-forward/node-property (rc=$rc9)"
  echo "  want: $(printf '%s' "$want9" | cat -v)"
  echo "  got:  $(printf '%s' "$got9" | cat -v)"
  exit 1
fi

# with-mode + named modes, ancestor-qualified patterns ((grp test) outranks
# the plain GI rule), define-language/declare-default-language case tables.
# Golden validated against the reference dazzle.
got10="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/langmode.dsl" "$HERE/axis.sgml")"
rc10=$?
want10="$(cat "$HERE/langmode.expected")"
if [ "$rc10" -ne 0 ] || [ "$got10" != "$want10" ]; then
  echo "dazzle-cli: FAIL langmode (rc=$rc10)"
  echo "  want: $(printf '%s' "$want10" | cat -v)"
  echo "  got:  $(printf '%s' "$got10" | cat -v)"
  exit 1
fi

# Inc-7 stderr fidelity: interpreter diagnostics carry the MessageReporter
# location prefix (<argv0>:<file>:<line>:<col>:<sev>:) resolved through the
# gathered style-spec body's chunk table into the external trace.scm entity,
# and -G disables tail-call replacement + prints the `called from here`
# backtrace. Golden (trace.expected, argv0 normalized to PROG) validated
# byte-identical against the reference openjade 1.3.2 incl. stdout `abc`.
# ★The status is 1 since 2026-12-25: the stylesheet reported an error (the
# reference: 0, its status speaks of the document alone).
# run from $HERE with RELATIVE paths — the displayed entity file name is the
# sysid resolved against the .dsl's directory as given (`trace.scm`).
got11="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -G -t sgml -d trace.dsl suite.sgml 2>"$OUT.trerr")"
rc11=$?
err11="$(sed "s|^$OUT|PROG|" "$OUT.trerr")"
want11="$(cat "$HERE/trace.expected")"
if [ "$rc11" -ne 1 ] || [ "$got11" != "abc" ] || [ "$err11" != "$want11" ]; then
  echo "dazzle-cli: FAIL trace (rc=$rc11)"
  echo "  out:  $(printf '%s' "$got11" | cat -v)"
  echo "  want: $(printf '%s' "$want11" | cat -v)"
  echo "  err:  $(printf '%s' "$err11" | cat -v)"
  exit 1
fi

# -V runtime variables (StyleEngine::defineVariable + the parseSpec cmdline
# part): name=value -> string, bare name -> #t, and the cmdline part parses
# BEFORE the stylesheet's parts, so -V mode=cli overrides the sheet's
# (define mode "sheet"). Golden minted from the reference dazzle.
got12="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d vdef.dsl -V mode=cli -V dbg axis.sgml 2>/dev/null)"
rc12=$?
want12="$(cat "$HERE/vdef.expected")"
if [ "$rc12" -ne 0 ] || [ "$got12" != "$want12" ]; then
  echo "dazzle-cli: FAIL -V runtime variables (rc=$rc12)"
  echo "  want: $(printf '%s' "$want12" | cat -v)"
  echo "  got:  $(printf '%s' "$got12" | cat -v)"
  exit 1
fi

# -E error limit (ParserApp): the document parse stops at the limit, prints
# the errorLimitExceeded info line, rc=1 (doc-parse errors only). stderr
# golden argv0-normalized, minted from the reference dazzle.
got13="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -E 2 -t sgml -d vdef.dsl -V mode=cli -V dbg elimit.sgml 2>"$OUT.elerr")"
rc13=$?
err13="$(sed 's|^[^:]*:|PROG:|' "$OUT.elerr")"
want13="$(cat "$HERE/elimit.expected")"
wanterr13="$(cat "$HERE/elimit.expected.err")"
if [ "$rc13" -ne 1 ] || [ "$got13" != "$want13" ] || [ "$err13" != "$wanterr13" ]; then
  echo "dazzle-cli: FAIL -E error limit (rc=$rc13)"
  echo "  want: $(printf '%s' "$want13" | cat -v)"
  echo "  got:  $(printf '%s' "$got13" | cat -v)"
  echo "  err:  $(printf '%s' "$err13" | cat -v)"
  exit 1
fi

# The ORDER of the messages when the document and the stylesheet both have
# something to say: the document's first, then what reading the stylesheet
# said, then what evaluating it says. The program reads the stylesheet BEFORE
# the document (for the memory's sake) and holds what that reading says until
# the document's messages are out; without the hold the stylesheet's syntax
# error comes first. Golden argv0-normalized, minted from the reference dazzle.
( cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d order.dsl order.sgml > /dev/null 2>"$OUT.orerr" )
errOrder="$(sed 's|^[^:]*:|PROG:|' "$OUT.orerr")"
if [ "$errOrder" != "$(cat "$HERE/order.expected.err")" ]; then
  echo "dazzle-cli: FAIL message order, document against stylesheet"
  echo "  got:  $(printf '%s' "$errOrder" | cat -v)"
  exit 1
fi

# --- 14: the getopt clone surface -------------------------------------------
# Options.scaly wired into the CLI: clustered shorts, attached option args,
# unique-prefix long names, `--`, the ?/-/= error renderings, -h/-v, -t
# prefix matching + unknownType, empty -o, -d SYSID#ID selection, default
# output type fot + <docbase>.fot naming. Every shape reference-verified
# against the reference dazzle 2026-07-30 (probe battery).
base14="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d map.dsl doc.sgml 2>/dev/null)"
for form in "-tsgml -d map.dsl doc.sgml" "-t s -d map.dsl doc.sgml" \
            "-dmap.dsl -t sgml doc.sgml" "-t sgml -d map.dsl -- doc.sgml"; do
  # shellcheck disable=SC2086
  got14="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" $form 2>/dev/null)"
  if [ "$got14" != "$base14" ]; then
    echo "dazzle-cli: FAIL getopt form ($form)"
    echo "  want: $(printf '%s' "$base14" | cat -v)"
    echo "  got:  $(printf '%s' "$got14" | cat -v)"
    exit 1
  fi
done

check_err() { # name rc want-rc errfile expected-lines...
  local name="$1" rc="$2" wantrc="$3" errf="$4"; shift 4
  local err; err="$(sed "s|^$OUT|PROG|" "$errf")"
  local want; want="$(printf '%s\n' "$@")"
  if [ "$rc" -ne "$wantrc" ] || [ "$err" != "$want" ]; then
    echo "dazzle-cli: FAIL $name (rc=$rc)"
    echo "  want: $(printf '%s' "$want" | cat -v)"
    echo "  err:  $(printf '%s' "$err" | cat -v)"
    exit 1
  fi
}

"$OUT" -Q 2>"$OUT.qerr" >/dev/null </dev/null; rc14=$?
check_err "getopt invalid option" "$rc14" 1 "$OUT.qerr" \
  'PROG:E: invalid option "Q"' \
  'PROG:I: Try the "--help" option for more information.'

"$OUT" --cat x 2>"$OUT.aerr" >/dev/null </dev/null; rc14=$?
check_err "getopt ambiguous long" "$rc14" 1 "$OUT.aerr" \
  'PROG:E: option "cat" is ambiguous' \
  'PROG:I: Try the "--help" option for more information.'

"$OUT" --version=x 2>"$OUT.eerr" >/dev/null </dev/null; rc14=$?
check_err "getopt erroneous arg" "$rc14" 1 "$OUT.eerr" \
  'PROG:E: option "version" doesn'"'"'t allow an argument' \
  'PROG:I: Try the "--help" option for more information.'

"$OUT" -d map.dsl -t 2>"$OUT.merr" >/dev/null </dev/null; rc14=$?
check_err "getopt missing option arg" "$rc14" 1 "$OUT.merr" \
  'PROG:E: invalid option "t"' \
  'PROG:I: Try the "--help" option for more information.'

# The help is the reference's line for line, but: the seven options of the
# engine say what they do (the reference: "Undocumented option (check the
# application's manual)."), the three long options that are dazzle's own
# follow them, and -f says "Write", which is what it does (the reference
# says "Append" and truncates the file all the same).
got14="$("$OUT" --help </dev/null | sed "s|$OUT|PROG|")"
rc14=$?
want14="$(cat "$HERE/getopt-help.expected")"
if [ "$rc14" -ne 0 ] || [ "$got14" != "$want14" ]; then
  echo "dazzle-cli: FAIL getopt --help (rc=$rc14)"
  diff <(printf '%s\n' "$want14") <(printf '%s\n' "$got14") | head -6
  exit 1
fi

# -v: the dazzle version on stderr, the run continues.
got14="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -v -t sgml -d map.dsl doc.sgml 2>"$OUT.verr")"
rc14=$?
# (a released program says its day and commit behind the number)
V14="$("$ROOT/tools/version.sh" dazzle)"
err14="$(sed -e "s|^$OUT|PROG|" -e "s|\"${V14//./\\.} [0-9-]* [0-9a-f]*\"|\"$V14\"|" "$OUT.verr")"
wanterr14="$(printf '%s\n' "PROG:I: \"dazzle\" version \"$V14\"")"
if [ "$rc14" -ne 0 ] || [ "$got14" != "$base14" ] || [ "$err14" != "$wanterr14" ]; then
  echo "dazzle-cli: FAIL getopt -v (rc=$rc14)"
  echo "  err:  $(printf '%s' "$err14" | cat -v)"
  exit 1
fi

# file-creating shapes run in a scratch workdir: default type is fot with
# <docbase>.fot naming. ★An unknown -t and an empty -o are reported as the
# reference reports them, and then the run ENDS with 1 and writes nothing
# (since 2026-12-25; the reference goes on with the default type and the
# default name, status 0). So do an empty type name, which the reference
# takes for the first of its table, and an option behind a type's name that
# the backend does not know (`-t sgml-htm` was `-t sgml`).
W14="$(mktemp -d)"
cp "$HERE/map.dsl" "$HERE/doc.sgml" "$W14/"
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -d map.dsl doc.sgml >/dev/null 2>defterr </dev/null; echo $? > rc )
if [ "$(cat "$W14/rc")" -ne 0 ] || [ ! -s "$W14/doc.fot" ]; then
  echo "dazzle-cli: FAIL getopt default type fot"
  ls "$W14"; exit 1
fi
rm -f "$W14/doc.fot"
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t bogus -d map.dsl doc.sgml >/dev/null 2>bogerr </dev/null; echo $? > rc )
err14="$(sed "s|^$OUT|PROG|" "$W14/bogerr" | head -1)"
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -e "$W14/doc.fot" ] \
   || [ "$err14" != 'PROG:E: unknown output type "bogus"' ]; then
  echo "dazzle-cli: FAIL getopt unknown type (err: $err14)"
  exit 1
fi
rm -f "$W14/doc.fot"
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t fot -d map.dsl -o '' doc.sgml >/dev/null 2>emperr </dev/null; echo $? > rc )
err14="$(sed "s|^$OUT|PROG|" "$W14/emperr" | head -1)"
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -e "$W14/doc.fot" ] \
   || [ "$err14" != 'PROG:E: empty output filename' ]; then
  echo "dazzle-cli: FAIL getopt empty -o (err: $err14)"
  exit 1
fi
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t '' -d map.dsl doc.sgml >emptout 2>empterr </dev/null; echo $? > rc )
err14="$(sed "s|^$OUT|PROG|" "$W14/empterr")"
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -e "$W14/doc.fot" ] || [ -s "$W14/emptout" ] \
   || [ "$err14" != 'PROG:E: unknown output type ""' ]; then
  echo "dazzle-cli: FAIL empty output type (err: $err14)"
  exit 1
fi
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t sgml-htm -d map.dsl doc.sgml >optout 2>opterr </dev/null; echo $? > rc )
err14="$(sed "s|^$OUT|PROG|" "$W14/opterr")"
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -s "$W14/optout" ] \
   || [ "$err14" != 'PROG:E: unknown option "htm" of output type "sgml"' ]; then
  echo "dazzle-cli: FAIL unknown output option (err: $err14)"
  exit 1
fi
# ... and the options behind a name are those of the name given last
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t sgml-raw -t fot -d map.dsl doc.sgml >/dev/null 2>lasterr </dev/null; echo $? > rc )
if [ "$(cat "$W14/rc")" -ne 0 ] || [ ! -s "$W14/doc.fot" ] || [ -s "$W14/lasterr" ]; then
  echo "dazzle-cli: FAIL -t given twice (err: $(cat "$W14/lasterr"))"
  exit 1
fi
rm -f "$W14/doc.fot"

# What a command line's status says, since 2026-12-25 (each case below is 0
# or silent or both in the reference, which is why none of them has a golden
# minted from it):
#   -o names the file of -t sgml and -t xml too (the reference ignores it
#   and writes to the standard output)
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t sgml -o out.sgml -d map.dsl doc.sgml >oout 2>oerr </dev/null; echo $? > rc )
if [ "$(cat "$W14/rc")" -ne 0 ] || [ -s "$W14/oout" ] || [ -s "$W14/oerr" ] || [ "$(cat "$W14/out.sgml")" != "$base14" ]; then
  echo "dazzle-cli: FAIL -o with -t sgml"; ls "$W14"; cat "$W14/oerr"
  exit 1
fi
#   an output file that cannot be created: said, 1, nothing processed
for t in fot sgml pdf; do
  ( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t "$t" -o nodir/out -d map.dsl doc.sgml >nout 2>nerr </dev/null; echo $? > rc )
  err14="$(sed "s|^$OUT|PROG|" "$W14/nerr")"
  if [ "$(cat "$W14/rc")" -ne 1 ] || [ -s "$W14/nout" ] \
     || [ "$err14" != 'PROG:E: cannot open output file "nodir/out" (No such file or directory)' ]; then
    echo "dazzle-cli: FAIL output file that cannot be created, -t $t (err: $err14)"
    exit 1
  fi
done
#   a stylesheet that is not there, or is a directory: said, 1, nothing read
#   or written (the reference says "cannot open" and writes the document's
#   text; this program read a missing file as an empty one and said nothing)
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d nosuch.dsl doc.sgml >mout 2>merr </dev/null; echo $? > rc )
err14="$(sed "s|^$OUT|PROG|" "$W14/merr")"
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -s "$W14/mout" ] \
   || [ "$err14" != 'PROG:E: cannot open "nosuch.dsl" (No such file or directory)' ]; then
  echo "dazzle-cli: FAIL stylesheet that is not there (err: $err14)"
  exit 1
fi
mkdir "$W14/adir"
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -d adir doc.sgml >dout 2>derr </dev/null; echo $? > rc )
err14="$(sed "s|^$OUT|PROG|" "$W14/derr")"
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -e "$W14/doc.fot" ] \
   || [ "$err14" != 'PROG:E: error reading "adir" (Is a directory)' ]; then
  echo "dazzle-cli: FAIL stylesheet that is a directory (err: $err14)"
  exit 1
fi
#   ... and a document that is a directory is said as one (what read(2) hands
#   back for a directory, where it hands back anything, was parsed)
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d map.dsl adir >ddout 2>dderr </dev/null; echo $? > rc )
err14="$(sed "s|^$OUT|PROG|" "$W14/dderr")"
if [ "$(cat "$W14/rc")" -ne 1 ] || [ "$err14" != 'PROG:E: cannot open "adir" (Is a directory)' ]; then
  echo "dazzle-cli: FAIL document that is a directory (err: $err14)"
  exit 1
fi
#   no -d: said before anything is read, 1 (the reference parses the
#   document first and ends with the status of that)
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" doc.sgml >sout 2>serr </dev/null; echo $? > rc )
err14="$(sed "s|^$OUT|PROG|" "$W14/serr")"
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -e "$W14/doc.fot" ] \
   || [ "$err14" != 'PROG:E: no DSSSL specification: use -d to specify' ]; then
  echo "dazzle-cli: FAIL no specification (err: $err14)"
  exit 1
fi
#   an unknown encoding, an unknown kind of warning, an error limit that is
#   no number: said as the reference says them, 1, nothing written
for bad in "-b nosuch|unknown encoding \"nosuch\"" "-w nosuch|unknown warning type \"nosuch\"" "-E many|invalid error limit"; do
  # shellcheck disable=SC2086
  ( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" ${bad%%|*} -t sgml -d map.dsl doc.sgml >bout 2>berr </dev/null; echo $? > rc )
  err14="$(sed "s|^$OUT|PROG|" "$W14/berr")"
  if [ "$(cat "$W14/rc")" -ne 1 ] || [ -s "$W14/bout" ] || [ "$err14" != "PROG:E: ${bad##*|}" ]; then
    echo "dazzle-cli: FAIL option argument not understood (${bad%%|*}; err: $err14)"
    exit 1
  fi
done
#   a catalog named with -c that is not there, or is a directory: said once,
#   1, nothing written (the reference says it for every parse that looks the
#   catalog up, goes on without it and ends with 1)
for bad in "nosuch.cat|cannot open \"nosuch.cat\" (No such file or directory)" "adir|cannot open \"adir\" (Is a directory)"; do
  ( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -c "${bad%%|*}" -t sgml -d map.dsl doc.sgml >cout 2>cerr </dev/null; echo $? > rc )
  err14="$(sed "s|^$OUT|PROG|" "$W14/cerr")"
  if [ "$(cat "$W14/rc")" -ne 1 ] || [ -s "$W14/cout" ] || [ "$err14" != "PROG:E: ${bad##*|}" ]; then
    echo "dazzle-cli: FAIL catalog that cannot be read (${bad%%|*}; err: $err14)"
    exit 1
  fi
done
#   an option of the pages given to a backend that has no pages: said, 1,
#   nothing written (it was taken and nothing came of it)
for bad in "-t sgml --origins|option \"origins\" is only for output type \"canvas\"" \
           "-t pdf --apart|option \"apart\" is only for output type \"canvas\"" \
           "-t fot --locations=l.json|option \"locations\" is only for the output types \"pdf\" and \"canvas\""; do
  rm -f "$W14/doc.fot" "$W14/doc.pdf" "$W14/l.json"
  # shellcheck disable=SC2086
  ( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" ${bad%%|*} -d map.dsl doc.sgml >pout 2>perr </dev/null; echo $? > rc )
  err14="$(sed "s|^$OUT|PROG|" "$W14/perr")"
  if [ "$(cat "$W14/rc")" -ne 1 ] || [ -s "$W14/pout" ] || [ -e "$W14/doc.fot" ] || [ -e "$W14/doc.pdf" ] || [ -e "$W14/l.json" ] \
     || [ "$err14" != "PROG:E: ${bad##*|}" ]; then
    echo "dazzle-cli: FAIL page option with another backend (${bad%%|*}; err: $err14)"
    exit 1
  fi
done
#   a definition of -V that is no expression: said, 1, nothing written (the
#   run went on without the definition)
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -V "(define x" -t sgml -d map.dsl doc.sgml >vout 2>verr </dev/null; echo $? > rc )
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -s "$W14/vout" ] || ! grep -q ':E: ' "$W14/verr"; then
  echo "dazzle-cli: FAIL -V that is no definition (rc=$(cat "$W14/rc"); err: $(head -2 "$W14/verr"))"
  exit 1
fi
#   a catalog's DOCTYPE entry gives its file to a document type declared by
#   its name alone -- in an XML document too, whose names keep their case (the
#   entry was looked up by the SGML declaration's own flag, which a
#   declaration read from a file never set, and matched no name written small)
printf '<!ELEMENT doc (p)>\n<!ELEMENT p (#PCDATA)>\n' > "$W14/byname.dtd"
printf 'DOCTYPE doc "byname.dtd"\n' > "$W14/byname.cat"
printf '<?xml version="1.0"?>\n<!DOCTYPE doc SYSTEM>\n<doc><p>found</p></doc>\n' > "$W14/byname.xml"
printf '(element doc (process-children))\n(element p (process-children))\n' > "$W14/byname.dsl"
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t sgml -c byname.cat -d byname.dsl "$ROOT/upstream/pubtext/xml.dcl" byname.xml >nout 2>nerr </dev/null; echo $? > rc )
if [ "$(cat "$W14/rc")" -ne 0 ] || [ -s "$W14/nerr" ] || [ "$(cat "$W14/nout")" != "found" ]; then
  echo "dazzle-cli: FAIL a catalog's DOCTYPE entry in XML (rc=$(cat "$W14/rc"); err: $(head -2 "$W14/nerr"))"
  exit 1
fi
#   -v and no document named: the version, 0, and the standard input is not
#   read (the reference goes on to read a document from it)
got14="$(cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -v 2>&1 < doc.sgml | sed "s|^$OUT|PROG|" | wc -l | tr -d ' ')"
( cd "$W14" && SCALY_HOME="$ROOT" "$OUT" --version >/dev/null 2>&1 < /dev/null; echo $? > rc )
if [ "$(cat "$W14/rc")" -ne 0 ] || [ "$got14" != 1 ]; then
  echo "dazzle-cli: FAIL -v alone (rc=$(cat "$W14/rc"), $got14 lines)"
  exit 1
fi
#   -f takes what is said of the STYLESHEET too, as the reference's does
#   (this program's took the parser's messages about the document alone)
( cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -G -f "$W14/messages" -t sgml -d trace.dsl suite.sgml >/dev/null 2>"$W14/ferr"; echo $? > "$W14/rc" )
if [ "$(cat "$W14/rc")" -ne 1 ] || [ -s "$W14/ferr" ] || [ "$(sed "s|^$OUT|PROG|" "$W14/messages")" != "$want11" ]; then
  echo "dazzle-cli: FAIL -f with a stylesheet's messages"; cat "$W14/ferr"
  exit 1
fi
#   -f takes what a BACKEND says by hand too: the line for the file of an
#   `entity` that cannot be opened was written to descriptor 2 whatever -f
#   said (the standard error output is empty now, and the file has the line)
gotF="$(SCALY_HOME="$ROOT" "$OUT" -f "$W14/said" -t sgml -d "$HERE/entityfall.dsl" "$HERE/axis.sgml" 2>"$W14/ferr")"; rcF=$?
if [ "$rcF" -ne 1 ] || [ "$gotF" != "FALLBACK" ] || [ -s "$W14/ferr" ] \
   || [ "$(sed "s|^$OUT|PROG|" "$W14/said")" != 'PROG:E: cannot open output file "no_such_dir/out.txt" (No such file or directory)' ]; then
  echo "dazzle-cli: FAIL -f with a backend's own message (rc=$rcF)"
  echo "  file: $(cat "$W14/said")"; echo "  err:  $(cat "$W14/ferr")"
  exit 1
fi
#   ... and so for every line a backend or the driver puts together by
#   hand: with -f the whole of what the run says is in the file, in the
#   order it was said, and nothing is on the standard error -- the warnings
#   of the MIF and of the TeX backend among the interpreter's messages, a
#   file the HTML backend cannot write (a directory of its name lies
#   there), and a file of a MIF book. (What the command itself says wrong
#   is said on the standard error before the file of -f is opened, here as
#   in the reference.)
WF="$W14/by-hand"; mkdir -p "$WF/out.css" "$WF/1.mif"
cp "$ROOT"/tests/dazzle/fot/*.sgml "$ROOT"/tests/dazzle/fot/*.dsl "$ROOT"/tests/dazzle/fot/*.scm "$WF/"
printf '<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">\n(element doc (process-children))\n(element p (make simple-page-sequence (make paragraph (process-children))))\n' > "$WF/book.dsl"
printf '<!DOCTYPE doc [<!ELEMENT doc - - (p+)><!ELEMENT p - - (#PCDATA)>]><doc><p>one</p><p>two</p></doc>\n' > "$WF/book.sgml"
by_hand() { # name want-status expected-file-or-line args...
  local name="$1" wrc="$2" want="$3"; shift 3
  rm -f "$WF/said"
  ( cd "$WF" && SCALY_HOME="$ROOT" SP_CHARSET_FIXED=YES SP_ENCODING=XML "$OUT" -f said "$@" > /dev/null 2> "$WF/err" ); local rc=$?
  local got; got="$(sed 's/^[^:]*:/PROG:/' "$WF/said" 2>/dev/null)"
  [ -f "$want" ] && want="$(cat "$want")"
  if [ "$rc" -ne "$wrc" ] || [ -s "$WF/err" ] || [ "$got" != "$want" ]; then
    echo "dazzle-cli: FAIL -f with a line written by hand, $name (rc=$rc)"
    echo "  want: $want" | head -4; echo "  file: $got" | head -4; echo "  err:  $(head -3 "$WF/err")"
    exit 1
  fi
}
by_hand "the MIF backend's warnings" 1 "$ROOT/tests/dazzle/mif/bad4.expected.err" -t mif -o o.mif -d bad4.dsl tdoc.sgml
by_hand "the TeX backend's warnings" 0 "$ROOT/tests/dazzle/tex/toy10.expected.err" -t tex -o o.tex -d toy10.dsl doc.sgml
by_hand "a file the HTML backend cannot write" 1 'PROG:E: cannot open output file "out.css" (Is a directory)' -t html -o out.html -d toy1.dsl doc.sgml
by_hand "a file of a MIF book" 1 'PROG:E: MIF: cannot open output file "1.mif" (Is a directory)' -t mif -o book.mif -d book.dsl book.sgml
#   what the load of the specification said is not lost where the run ends
#   behind it for a file that cannot be created: the output file, and the
#   file of --locations (the syntax error of order.dsl was dropped, and the
#   user learned of the file alone)
( cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -t fot -o "$W14/no_such_dir/o.fot" -d order.dsl order.sgml > /dev/null 2>"$W14/herr"; echo $? > "$W14/rc" )
check_err "held messages, an output file that cannot be created" "$(cat "$W14/rc")" 1 "$W14/herr" \
  'PROG:order.dsl:4:14:E: missing closing parenthesis' \
  "PROG:E: cannot open output file \"$W14/no_such_dir/o.fot\" (No such file or directory)"
( cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -t canvas -o "$W14/o.json" --locations "$W14/no_such_dir/l.json" -d order.dsl order.sgml > /dev/null 2>"$W14/herr"; echo $? > "$W14/rc" )
check_err "held messages, a --locations file that cannot be created" "$(cat "$W14/rc")" 1 "$W14/herr" \
  'PROG:order.dsl:4:14:E: missing closing parenthesis' \
  "PROG:E: cannot open output file \"$W14/no_such_dir/l.json\" (No such file or directory)"
if [ -e "$W14/o.json" ]; then
  echo "dazzle-cli: FAIL a --locations file that cannot be created: the page description was written all the same"; exit 1
fi
#   a file of a MIF book's component that cannot be written (a directory of
#   its name lies there) is an error of the run: said, status 1 -- it was
#   said and the status 0, as the reference's; the name in quotes, as the
#   reference writes an argument of a message
mkdir -p "$W14/mifbook/1.mif"
printf '<!DOCTYPE doc [<!ELEMENT doc - - (p+)><!ELEMENT p - - (#PCDATA)>]><doc><p>one</p><p>two</p></doc>\n' > "$W14/mifbook/doc.sgml"
printf '<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN">\n(element doc (process-children))\n(element p (make simple-page-sequence (make paragraph (process-children))))\n' > "$W14/mifbook/book.dsl"
( cd "$W14/mifbook" && SCALY_HOME="$ROOT" "$OUT" -t mif -o book.mif -d book.dsl doc.sgml > /dev/null 2>"$W14/merr"; echo $? > "$W14/rc" )
if [ "$(cat "$W14/rc")" -ne 1 ] || ! grep -q ':E: MIF: cannot open output file "1.mif" (' "$W14/merr" || [ ! -s "$W14/mifbook/2.mif" ] || [ ! -s "$W14/mifbook/book.mif" ]; then
  echo "dazzle-cli: FAIL a file of a MIF book that cannot be written (rc=$(cat "$W14/rc"))"; cat "$W14/merr"; ls "$W14/mifbook"
  exit 1
fi
#   A specification that is USED (external-specification) is parsed with
#   what the command line gave the parse of the one that is named: -i
#   reaches a marked section of it, -c the catalog it needs, -D finds it in
#   a search directory -- and beside the stylesheet when the engine is
#   started elsewhere --, -w says its warnings, and -R keeps it from being
#   read where it lies outside the search directories. (It was parsed with
#   the engine's catalog alone, and its name was opened from the directory
#   the engine was started in.) The first five are the reference's answers.
ext_case() { # name want-status want-output want-error-pattern directory args...
  local name="$1" wrc="$2" wout="$3" werr="$4" dir="$5"; shift 5
  local got; got="$(cd "$HERE/ext/$dir" && SCALY_HOME="$ROOT" "$OUT" "$@" 2>"$W14/xerr")"; local rc=$?
  if [ "$rc" -ne "$wrc" ] || [ "$got" != "$wout" ] \
     || { [ -z "$werr" ] && [ -s "$W14/xerr" ]; } || { [ -n "$werr" ] && ! grep -q "$werr" "$W14/xerr"; }; then
    echo "dazzle-cli: FAIL an external specification, $name (rc=$rc)"
    echo "  got:  $(printf '%s' "$got" | cat -v)"; echo "  err:  $(cat "$W14/xerr")"
    exit 1
  fi
}
ext_case "without -i" 0 "top plain lib plain" "" . -t sgml -d itop.dsl doc.sgml
ext_case "-i" 0 "top fancy lib fancy" "" . -i fancy -t sgml -d itop.dsl doc.sgml
ext_case "-c" 0 "lib catalogued" "" . -c cat/catalog -t sgml -d ctop.dsl doc.sgml
ext_case "-D, found in a search directory" 0 "lib searched" "" . -D found -t sgml -d stop.dsl doc.sgml
ext_case "-D, started elsewhere" 0 "top plain lib plain" "" cat -D ../found -t sgml -d ../itop.dsl ../doc.sgml
ext_case "-D, started elsewhere, found in a search directory" 0 "lib searched" "" cat -D ../found -t sgml -d ../stop.dsl ../doc.sgml
ext_case "-R, under a search directory" 0 "top plain lib plain" "" . -R -D . -t sgml -d itop.dsl doc.sgml
ext_case "-R, outside the search directories" 1 "onetwo" 'cannot find "./../ilib.dsl"; tried $' found -R -D . -t sgml -d rtop.dsl doc.sgml
#   (-w: the warning of the document type is said for each of the two parses)
( cd "$HERE/ext" && SCALY_HOME="$ROOT" "$OUT" -w unused-param -t sgml -d itop.dsl doc.sgml >/dev/null 2>"$W14/xerr" )
if [ "$(grep -c ':W: unused parameter entity "DSSSLDTD"' "$W14/xerr")" != 2 ]; then
  echo "dazzle-cli: FAIL an external specification, -w: $(grep -c ':W:' "$W14/xerr") warnings, 2 expected"; cat "$W14/xerr"
  exit 1
fi
#   -D does not keep the stylesheet from being read (with a search directory
#   the architecture's meta-DTD, which the engine's catalog names by a
#   relative name, was not found, and the document was processed without
#   rules, status 0); and with -R the program's own catalog and DTDs are
#   read where the stylesheet lies under a directory named with -D
gotD="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -D "$W14" -t sgml -d public.dsl suite.sgml 2>"$W14/Derr")"; rcD=$?
gotR="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -R -D . -t sgml -d public.dsl suite.sgml 2>"$W14/Rerr")"; rcR=$?
if [ "$rcD" -ne 0 ] || [ "$gotD" != "$want4" ] || [ -s "$W14/Derr" ] || [ "$rcR" -ne 0 ] || [ "$gotR" != "$want4" ] || [ -s "$W14/Rerr" ]; then
  echo "dazzle-cli: FAIL -D / -R with a stylesheet (rc=$rcD/$rcR)"; head -3 "$W14/Derr" "$W14/Rerr"
  exit 1
fi
#   -i reaches a marked section of the STYLESHEET, as in the reference,
#   whose specification parser has the options of the command line (the
#   customization layer of two stylesheets in one file, `-i html`)
cat > "$W14/layer.dsl" <<'LAYER'
<!DOCTYPE style-sheet PUBLIC "-//James Clark//DTD DSSSL Style Sheet//EN" [
<!ENTITY % fancy "IGNORE">
<![%fancy;[
<!ENTITY word "fancy">
]]>
<!ENTITY word "plain">
]>
<style-sheet><style-specification><style-specification-body>
(root (literal "&word;"))
</style-specification-body></style-specification></style-sheet>
LAYER
gotI0="$(cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d layer.dsl doc.sgml 2>/dev/null)"
gotI1="$(cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -i fancy -t sgml -d layer.dsl doc.sgml 2>/dev/null)"
if [ "$gotI0" != "plain" ] || [ "$gotI1" != "fancy" ]; then
  echo "dazzle-cli: FAIL -i and a stylesheet's marked section (without: $gotI0, with: $gotI1)"
  exit 1
fi
rm -rf "$W14"

# -d SYSID#ID: selects the style-specification with that (upcased) ID; a
# missing ID reports noStyleSpec, as the reference does -- and, since
# 2026-12-25, ends the run with 1 and nothing written (the reference
# processes with no rules, status 0).
got14="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d wrapped.dsl#main suite.sgml 2>/dev/null)"
rc14=$?
if [ "$rc14" -ne 0 ] || [ "$got14" != "$want3" ]; then
  echo "dazzle-cli: FAIL getopt -d#ID (rc=$rc14, got: $got14)"
  exit 1
fi
got14="$(cd "$HERE" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d wrapped.dsl#nosuch suite.sgml 2>"$OUT.iderr")"
rc14=$?
err14="$(sed "s|^$OUT|PROG|" "$OUT.iderr")"
if [ "$rc14" -ne 1 ] || [ -n "$got14" ] \
   || [ "$err14" != 'PROG:E: no style-specification or external-specification with ID "NOSUCH"' ]; then
  echo "dazzle-cli: FAIL getopt -d#ID notfound (rc=$rc14, err: $err14)"
  exit 1
fi

# a multi-file document merges into ONE entity (the last file names the
# default output base — covered by the reference probes; here: same stdout).
W14="$(mktemp -d)"
cp "$HERE/map.dsl" "$W14/"
head -c 60 "$HERE/doc.sgml" > "$W14/d1.part"
tail -c +61 "$HERE/doc.sgml" > "$W14/d2.part"
got14="$(cd "$W14" && SCALY_HOME="$ROOT" "$OUT" -t sgml -d map.dsl d1.part d2.part 2>/dev/null)"
rc14=$?
if [ "$rc14" -ne 0 ] || [ "$got14" != "$base14" ]; then
  echo "dazzle-cli: FAIL getopt multi-file merge (rc=$rc14)"
  echo "  want: $(printf '%s' "$base14" | cat -v)"
  echo "  got:  $(printf '%s' "$got14" | cat -v)"
  exit 1
fi
rm -rf "$W14"

# The program carries its DSSSL prolog and the catalog with the DTDs that read
# a stylesheet (dazzle/DssslData.scaly, generated by tools/dssslgen.py): from an
# EMPTY directory, without SCALY_HOME and with a home of its own, the prolog
# (ids.dsl: map, node-list->list) and a stylesheet named by PUBLIC identifier
# (public.dsl) answer as they do in the tree -- before 2026-10-06 the prolog
# was silently missing there. And the generated module is what dsssl/ gives.
WE="$(mktemp -d)"
gotE1="$(cd "$WE" && env -u SCALY_HOME HOME="$WE/home" USERPROFILE="$WE/home" "$OUT" -t sgml -d "$HERE/ids.dsl" "$HERE/suite.sgml" 2>"$WE/e1.err")"; rcE1=$?
gotE2="$(cd "$WE" && env -u SCALY_HOME HOME="$WE/home" USERPROFILE="$WE/home" "$OUT" -t sgml -d "$HERE/public.dsl" "$HERE/suite.sgml" 2>"$WE/e2.err")"; rcE2=$?
wantE2="$(SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$HERE/public.dsl" "$HERE/suite.sgml")"
if [ "$rcE1" -ne 0 ] || [ "$gotE1" != "$want2" ] || [ "$rcE2" -ne 0 ] || [ "$gotE2" != "$wantE2" ] || [ -z "$gotE2" ] \
   || [ ! -f "$(ls -d "$WE"/home/.cache/dazzle/dsssl-*/ | head -1)catalog" ]; then
  echo "dazzle-cli: FAIL own data, away from the tree (rc=$rcE1/$rcE2)"
  head -3 "$WE/e1.err" "$WE/e2.err"
  exit 1
fi
rm -rf "$WE"
if ! python3 "$ROOT/tools/dssslgen.py" --check > /dev/null; then
  echo "dazzle-cli: FAIL (dazzle/DssslData.scaly is not what dsssl/ gives -- run tools/dssslgen.py)"
  exit 1
fi

# MS-DOS file names (the reference's SP_MSDOS_FILENAMES, asked at run time:
# SP_FILENAMES, else the system): a stylesheet named with backslashes pulls
# in the entity beside it, the catalog list is separated by `;` and its
# entries by backslashes, the document lies under a backslash path -- the way
# a Windows batch file calls the program. Read as POSIX names the same call
# does not find the stylesheet (since 2026-12-25 it says so and writes
# nothing; before, the document's text alone, at rc 0); that is the negative
# control.
WM="$(mktemp -d)"
mkdir -p "$WM/XMLModel/generator" "$WM/XMLModel/dsssl" "$WM/sub" "$WM/home"
cp "$HERE/msdos/gen/map.dsl" "$HERE/msdos/gen/rules.scm" "$WM/XMLModel/generator/"
cp "$ROOT/packages/dazzle/$("$ROOT/tools/version.sh" dazzle)"/dsssl/* "$WM/XMLModel/dsssl/"
cp "$HERE/msdos/doc.sgml" "$WM/sub/"
msdos_run() { ( cd "$WM" && env -u SCALY_HOME HOME="$WM/home" USERPROFILE="$WM/home" SP_FILENAMES="$1" \
  'SGML_CATALOG_FILES=nosuch\catalog;XMLModel\dsssl\catalog' "$OUT" -t sgml -d 'XMLModel\generator\map.dsl' 'sub\doc.sgml' 2>"$WM/$1.err" ); }
gotM="$(msdos_run msdos)"
gotP="$(msdos_run posix)"
# The negative control needs a system that reads a backslash as part of a
# NAME: Windows takes it as a separator whatever the program's file-name
# rules are, so there the POSIX reading finds the entity too.
neg_ok=1
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) ;; *) [ "$gotP" = "from!rules!" ] && neg_ok=0 ;; esac
if [ "$gotM" != "from!rules!" ] || [ "$neg_ok" = 0 ] || ! grep -q 'cannot open "nosuch/catalog"' "$WM/msdos.err"; then
  echo "dazzle-cli: FAIL MS-DOS file names"
  echo "  msdos: $(printf '%s' "$gotM" | cat -v) / $(head -2 "$WM/msdos.err" | cut -c1-160)"
  echo "  posix: $(printf '%s' "$gotP" | cat -v)"
  exit 1
fi
# ... and the line terminator is the system's (the reference's SP_LINE_TERM,
# asked at run time: SP_LINE_TERM, else with the file names): a file the
# transformation backend writes ends its lines CR LF there and LF elsewhere,
# the same text otherwise.
printf '(declare-flow-object-class formatting-instruction "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")\n(declare-flow-object-class entity "UNREGISTERED::James Clark//Flow Object Class::entity")\n(element doc (make entity system-id: "lines.txt" (make formatting-instruction data: "one\r") (make formatting-instruction data: "two\r")))\n' > "$WM/lines.dsl"
lines_run() { ( cd "$WM" && rm -f lines.txt && env -u SCALY_HOME HOME="$WM/home" USERPROFILE="$WM/home" "$@" "$OUT" -t sgml -d lines.dsl sub/doc.sgml > /dev/null 2>"$WM/lines.err" && od -An -c lines.txt | tr -s ' \n' ' ' ); }
gotCRLF="$(lines_run SP_LINE_TERM=crlf)"
gotLF="$(lines_run SP_LINE_TERM=lf)"
gotFollow="$(lines_run SP_FILENAMES=msdos)"
if [ "$gotCRLF" != " o n e \r \n t w o \r \n " ] || [ "$gotLF" != " o n e \n t w o \n " ] || [ "$gotFollow" != "$gotCRLF" ]; then
  echo "dazzle-cli: FAIL line terminator"
  echo "  crlf: '$gotCRLF'  lf: '$gotLF'  with MS-DOS file names: '$gotFollow'"; head -2 "$WM/lines.err"
  exit 1
fi
# A file LARGER than the buffer a redirected entity is given: the backend
# writes such a file out in pieces as it goes (TransformFOTBuilder.spill)
# instead of holding all of it until the entity ends. One string of 640 000
# characters between two short ones -- the pieces must come out as the whole,
# in order, each record end once.
printf '(declare-flow-object-class formatting-instruction "UNREGISTERED::James Clark//Flow Object Class::formatting-instruction")\n(declare-flow-object-class entity "UNREGISTERED::James Clark//Flow Object Class::entity")\n(define (rep n s) (let loop ((i 0) (acc "")) (if (= i n) acc (loop (+ i 1) (string-append acc s)))))\n(element doc (make entity system-id: "big.txt" (make formatting-instruction data: "head\r") (make formatting-instruction data: (rep 40000 "0123456789abcde\r")) (make formatting-instruction data: "tail\r")))\n' > "$WM/big.dsl"
( cd "$WM" && rm -f big.txt && env -u SCALY_HOME HOME="$WM/home" USERPROFILE="$WM/home" SP_LINE_TERM=lf "$OUT" -t sgml -d big.dsl sub/doc.sgml > /dev/null 2>"$WM/big.err" )
{ echo head; yes 0123456789abcde | head -40000; echo tail; } > "$WM/big.want"
if ! cmp -s "$WM/big.txt" "$WM/big.want"; then
  echo "dazzle-cli: FAIL a file larger than its buffer"
  echo "  $(wc -c < "$WM/big.txt" 2>/dev/null) bytes, want $(wc -c < "$WM/big.want"); $(head -2 "$WM/big.err")"
  exit 1
fi
rm -rf "$WM"

# The output options of the transformation backend. `-t sgml` writes a tag
# over several lines and a record end right behind a start tag or before an
# end tag as &#13; (an SGML parser would drop it); `-t sgml-raw`, the
# reference's, closes a tag where it ends and parts attributes by a blank;
# `-t sgml-html`, which the reference lacks, is raw with such a record end
# written as the line end it is -- for output read as HTML, which keeps it.
# The first two goldens are what the engine wrote before there was the third
# option: no stylesheet written for them writes another byte.
for option in sgml sgml-raw sgml-html; do
  gotH="$(SCALY_HOME="$ROOT" "$OUT" -t "$option" -d "$HERE/htmlre.dsl" "$HERE/suite.sgml")"
  rcH=$?
  wantH="$(cat "$HERE/htmlre.$option.expected")"
  if [ "$rcH" -ne 0 ] || [ "$gotH" != "$wantH" ]; then
    echo "dazzle-cli: FAIL output option -t $option (rc=$rcH)"
    echo "  want: $(printf '%s' "$wantH" | cat -v)"
    echo "  got:  $(printf '%s' "$gotH" | cat -v)"
    exit 1
  fi
done

# file-copy, the class of the transformation backend that lays a file beside
# the files it writes, and the procedure a stylesheet asks for a class
# (copy.dsl). The file copied holds every byte value and a line end of each
# kind: it must come out byte for byte under each of the four options, in
# directories the copy makes (all levels), below a directory flow object,
# through a port; once where it is asked for twice; not opened for writing
# where it lies with these bytes already -- one such file may not be written
# at all, and the source copied onto itself is the other; and written where
# other bytes lie. What cannot be read and a name that leaves the output are
# said, nothing is written for them, the run goes on and its own output is
# whole. (The exit status of such a run is that of one with an entity whose
# file cannot be opened, and is not held here.)
WC="$(mktemp -d)"
copy_fixture() {
  mkdir -p "$1/src" "$1/there"
  for i in $(seq 0 255); do printf "\\$(printf '%03o' "$i")"; done > "$1/src/all.bin"
  printf 'a\r\nb\rc\nd' >> "$1/src/all.bin"
  printf 'other' > "$1/src/other.bin"
  : > "$1/src/empty.bin"
  cp "$1/src/all.bin" "$1/there/same.bin"
  chmod 444 "$1/there/same.bin"
  printf 'old' > "$1/there/old.bin"
}
wantC='<known file-copy="yes" directory="yes" element="yes" paragraph="yes" sequence="yes" page-footnote="no" nonsense="no" of-the-standard="no"></known>end'
wantCerr='PROG:E: cannot copy file "src/other.bin" to "site/fig/all.bin" (already copied from "src/all.bin")
PROG:E: cannot copy file "src/none.bin" (No such file or directory)
PROG:E: cannot copy file "src" (is a directory)
PROG:E: cannot copy file "src/all.bin" (the system-id is empty)
PROG:E: cannot copy file "src/all.bin" to "/all.bin" (the system-id is an absolute path)
PROG:E: cannot copy file "src/all.bin" to "a/../../all.bin" (the system-id has a .. part)
PROG:E: cannot copy file "src/all.bin" to ".." (the system-id has a .. part)'
wantCfiles='a/..b/all.bin a/b/c/all.bin a/empty.bin a/url.bin port/all.bin site/fig/all.bin site/page.txt src/all.bin src/empty.bin src/other.bin there/old.bin there/same.bin '
for option in sgml sgml-raw sgml-html xml; do
  copy_fixture "$WC/$option"
  gotC="$(cd "$WC/$option" && SCALY_HOME="$ROOT" "$OUT" -t "$option" -d "$HERE/copy.dsl" "$HERE/suite.sgml" 2>"$WC/$option.err")"
  errC="$(sed "s|^$OUT|PROG|" "$WC/$option.err")"
  filesC="$(cd "$WC/$option" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | tr '\n' ' ')"
  badC=""
  [ "$(wc -c < "$WC/$option/src/all.bin" | tr -d ' ')" = 264 ] || badC="$badC the fixture"
  for f in a/b/c/all.bin a/url.bin a/..b/all.bin port/all.bin site/fig/all.bin there/same.bin there/old.bin; do
    cmp -s "$WC/$option/src/all.bin" "$WC/$option/$f" || badC="$badC $f"
  done
  [ -s "$WC/$option/a/empty.bin" ] && badC="$badC a/empty.bin"
  [ "$(cat "$WC/$option/site/page.txt" 2>/dev/null)" = page ] || badC="$badC site/page.txt"
  # the output itself: only the option that writes a tag on one line and
  # closes an element as SGML does is held here; the files are, under all
  if [ "$option" = sgml-raw ] && [ "$gotC" != "$wantC" ]; then badC="$badC the output"; fi
  case "$gotC" in *of-the-standard*end) ;; *) badC="$badC the output's end" ;; esac
  if [ -n "$badC" ] || [ "$errC" != "$wantCerr" ] || [ "$filesC" != "$wantCfiles" ]; then
    echo "dazzle-cli: FAIL file-copy -t $option (wrong:${badC:- nothing})"
    echo "  got:   $(printf '%s' "$gotC" | cat -v)"
    echo "  files: $filesC"
    echo "  err:   $errC"
    exit 1
  fi
done
# ... and under a backend that is not the transformation's the flow object is
# nothing: no file, no word -- of what cannot be read either.
copy_fixture "$WC/pdf"
( cd "$WC/pdf" && SCALY_HOME="$ROOT" DAZZLE_FONTS= "$OUT" -t pdf -o copy.pdf -d "$HERE/copy.dsl" "$HERE/suite.sgml" > "$WC/pdf.out" 2> "$WC/pdf.err" )
rcP=$?
filesP="$(cd "$WC/pdf" && find . -type f | sed 's|^\./||' | LC_ALL=C sort | tr '\n' ' ')"
if [ "$rcP" -ne 0 ] || [ -s "$WC/pdf.out" ] || [ -s "$WC/pdf.err" ] \
   || [ "$filesP" != 'copy.pdf src/all.bin src/empty.bin src/other.bin there/old.bin there/same.bin ' ] \
   || [ "$(cat "$WC/pdf/there/old.bin")" != old ]; then
  echo "dazzle-cli: FAIL file-copy -t pdf (rc=$rcP)"
  echo "  files: $filesP"
  echo "  said:  $(head -3 "$WC/pdf.out" "$WC/pdf.err")"
  exit 1
fi
# The procedure is asked with a string.
printf '(define class-known? (external-procedure "UNREGISTERED::Dazzle//Procedure::flow-object-class?"))\n(root (literal (if (class-known? 7) "yes" "no")))\n' > "$WC/asked.dsl"
SCALY_HOME="$ROOT" "$OUT" -t sgml -d "$WC/asked.dsl" "$HERE/suite.sgml" > /dev/null 2> "$WC/asked.err"
if ! grep -qF ':E: 1st argument for primitive "flow-object-class?" of wrong type: "7" not a string' "$WC/asked.err"; then
  echo "dazzle-cli: FAIL flow-object-class? asked with a number"
  echo "  err: $(head -2 "$WC/asked.err")"
  exit 1
fi
chmod -R u+w "$WC"; rm -rf "$WC"

echo "dazzle-cli: PASS"
