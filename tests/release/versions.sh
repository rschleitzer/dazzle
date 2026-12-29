#!/usr/bin/env bash
# tests/release/versions.sh — a package's next version: tools/next-version.sh
# against a scratch copy of the packages.
#
#   tests/release/versions.sh
#
# The script renames the directory of a package and rewrites what names the
# old number. What it must not leave behind is the number a program says for
# itself: the engine's is a line of the module of its command line, which
# tools/release.sh and tools/release-web.sh stamp for a release and stop at
# when it is not what they look for -- after a renumbering that left it,
# `dazzle -v` said the old number and the next release failed at its first
# step. Held here for each of the three packages, in a repository of its own
# made of a copy of packages/ and tools/ (the script works with git, and
# never in this tree): the directory, every `package <name> <version>`
# declaration, the version line, the very test the release scripts make, and
# the refusals.
#
# Builds nothing; needs git. SKIPS by name without one.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
command -v git > /dev/null || { echo "release-versions: SKIP (no git)"; exit 0; }
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
fail=0
checks=0
ok() { checks=$((checks + 1)); }
bad() { echo "  $1"; fail=1; }

fresh() { # a repository of a copy of the packages, the tools and what declares a package
  rm -rf "$W/tree"
  mkdir -p "$W/tree/packages"
  local each
  for each in dazzle dssslls opensp; do cp -R "$ROOT/packages/$each" "$W/tree/packages/$each"; done
  cp -R "$ROOT/tools" "$W/tree/tools"
  mkdir -p "$W/tree/web"
  cp "$ROOT"/web/*.scaly "$W/tree/web/" 2> /dev/null
  ( cd "$W/tree" && git init -q . && git add -A . \
    && git -c user.name=test -c user.email=test@localhost commit -q -m copy ) > /dev/null 2>&1 \
    || { echo "release-versions: FAIL (no repository in the scratch directory)"; exit 1; }
}
bumped() { # a version one higher in its last number
  echo "$1" | awk -F. '{ printf "%d.%d.%d\n", $1, $2, $3 + 1 }'
}

for p in dazzle dssslls opensp; do
  fresh
  old="$(cd "$W/tree" && tools/version.sh "$p")"
  new="$(bumped "$old")"
  olde="$(echo "$old" | sed 's/\./\\./g')"
  declared="$(cd "$W/tree" && git grep -l "^package $p $olde\$" -- '*.scaly' | wc -l | tr -d ' ')"
  ( cd "$W/tree" && tools/next-version.sh "$p" "$new" ) > "$W/out" 2> "$W/err"; rc=$?
  if [ "$rc" != 0 ]; then bad "$p: next-version ended with $rc"; cat "$W/err"; continue; fi
  ok
  [ -d "$W/tree/packages/$p/$new" ] && [ ! -d "$W/tree/packages/$p/$old" ] && ok || bad "$p: the directory was not renamed"
  [ "$(cd "$W/tree" && tools/version.sh "$p")" = "$new" ] && ok || bad "$p: tools/version.sh does not say $new"
  left="$(cd "$W/tree" && grep -rl --include='*.scaly' "^package $p $olde\$" packages web | wc -l | tr -d ' ')"
  [ "$left" = 0 ] && ok || bad "$p: $left files still declare $p $old"
  now="$(cd "$W/tree" && grep -rl --include='*.scaly' "^package $p $new\$" packages web | wc -l | tr -d ' ')"
  [ "$now" = "$declared" ] && ok || bad "$p: $now files declare $p $new, $declared declared $old"
  # no file of the package says the old number as its own any more
  said="$(cd "$W/tree" && grep -rlE --include='*.scaly' "^    StringC?\\(\"$olde\"\\)\$" "packages/$p/$new" | wc -l | tr -d ' ')"
  [ "$said" = 0 ] && ok || bad "$p: $said files of the package still say \"$old\" as its version"
done

# the engine: the line the release scripts stamp is there, by their own test
fresh
old="$(cd "$W/tree" && tools/version.sh dazzle)"
new="$(bumped "$old")"
( cd "$W/tree" && tools/next-version.sh dazzle "$new" ) > /dev/null 2>&1
grep -q "^    StringC(\"$new\")\$" "$W/tree/packages/dazzle/$new/dazzle/Cli.scaly" && ok \
  || bad "dazzle: Cli.scaly does not say $new -- tools/release.sh would stop at 'the version line ... is not where it was'"
for s in release.sh release-web.sh; do
  grep -q 'grep -q "^    StringC(\\"$V\\")\\$" "$STAMPED"' "$ROOT/tools/$s" && ok \
    || bad "tools/$s no longer looks for the version line this test holds: change the test with it"
done
# the language server answers its own
v="$(cd "$W/tree" && tools/version.sh dssslls)"
grep -q "^    String(\"$v\")\$" "$W/tree/packages/dssslls/$v/dssslls/server.scaly" && ok \
  || bad "dssslls: server.scaly has no line that says its version $v"

# a version line that is not where the script can rewrite it is a failure, not a renumbering
fresh
old="$(cd "$W/tree" && tools/version.sh dazzle)"
new="$(bumped "$old")"
sed -i.bak "s/^    StringC(\"$old\")\$/    StringC(\"$old\" )/" "$W/tree/packages/dazzle/$old/dazzle/Cli.scaly" && rm -f "$W/tree/packages/dazzle/$old/dazzle/Cli.scaly.bak"
( cd "$W/tree" && git -c user.name=test -c user.email=test@localhost commit -q -a -m moved ) > /dev/null 2>&1
( cd "$W/tree" && tools/next-version.sh dazzle "$new" ) > "$W/out" 2> "$W/err"; rc=$?
[ "$rc" != 0 ] && grep -q 'Cli.scaly has no line' "$W/err" && ok || bad "dazzle: a version line that was not rewritten went unsaid (status $rc)"

# the refusals
fresh
old="$(cd "$W/tree" && tools/version.sh opensp)"
( cd "$W/tree" && tools/next-version.sh opensp "$old" ) > /dev/null 2>&1; rc=$?
[ "$rc" = 1 ] && ok || bad "a version that is not higher was taken (status $rc)"
( cd "$W/tree" && tools/next-version.sh opensp 1.0 ) > /dev/null 2>&1; rc=$?
[ "$rc" = 2 ] && ok || bad "a version of two numbers was taken (status $rc)"
echo ';' >> "$W/tree/packages/opensp/$old/opensp.scaly"
( cd "$W/tree" && tools/next-version.sh opensp "$(bumped "$old")" ) > /dev/null 2>&1; rc=$?
[ "$rc" = 1 ] && ok || bad "a package with uncommitted changes was renumbered (status $rc)"

if [ "$fail" != 0 ]; then echo "release-versions: FAIL"; exit 1; fi
echo "release-versions: PASS ($checks checks)"
