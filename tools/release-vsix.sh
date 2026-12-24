#!/usr/bin/env bash
# tools/release-vsix.sh — the extension for Visual Studio Code as packages
# one installs: for each system an archive of tools/release.sh lies for, a
# .vsix with that system's dssslls and dazzle in it, and one without a
# program for every other system.
#
#   tools/release-vsix.sh [dir]            # default dist/: where the archives
#                                          # lie and the packages go
#
# What it needs: node with npm; the network, for the eight packages
# editors/vscode/package-lock.json pins and for the packer -- unless
# editors/vscode/node_modules is there already and $VSCE names a packer
# (the command, as one word or several: VSCE="node /path/to/vsce").
#
# What it makes, for the extension's version <v> of editors/vscode/package.json:
#   dsssl-<v>-darwin-arm64.vsix   from dazzle-<day>-<commit>-darwin-arm64.tar.gz
#   dsssl-<v>-darwin-x64.vsix     ...-darwin-x86_64.tar.gz
#   dsssl-<v>-linux-x64.vsix      ...-linux-x86_64.tar.gz
#   dsssl-<v>-linux-arm64.vsix    ...-linux-aarch64.tar.gz
#   dsssl-<v>-win32-x64.vsix      ...-windows-x86_64.zip
#   dsssl-<v>-win32-arm64.vsix    ...-windows-arm64.zip
#   dsssl-<v>.vsix                no program: dssslls and dazzle of the PATH
# each with a checksum beside it. The names behind the version are the
# targets Visual Studio Code knows a system by; a package made for one is
# installed on that one alone, and the Marketplace hands each machine its own.
#
# A package for a system holds bin/dssslls and bin/dazzle (with .exe on
# Windows) and bin/xml.dcl; the extension starts what lies there unless the
# settings name another program (editors/vscode/extension.js).
#
# The tree is not written into: the extension is copied to a scratch
# directory and packed there.
set -eu
cd "$(dirname "$0")/.."
ROOT="$PWD"
DIR="${1:-dist}"
case "$DIR" in /*) ;; *) DIR="$ROOT/$DIR" ;; esac
[ -d "$DIR" ] || { echo "release-vsix: FAIL — no directory $DIR"; exit 1; }
command -v node > /dev/null 2>&1 || { echo "release-vsix: FAIL — no node"; exit 1; }

W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
E="$W/extension"
mkdir -p "$E"
# the files of the extension that git knows, and nothing a build left there
git ls-files -z editors/vscode | while IFS= read -r -d '' f; do
  mkdir -p "$E/$(dirname "${f#editors/vscode/}")"
  cp "$f" "$E/${f#editors/vscode/}"
done
V="$(node -e 'console.log(require(process.argv[1]).version)' "$E/package.json")"
[ -n "$V" ] || { echo "release-vsix: FAIL — no version in editors/vscode/package.json"; exit 1; }

# what the entry needs beside it, as package-lock.json pins it
if [ -d editors/vscode/node_modules/vscode-languageclient ] && [ -n "${VSCE:-}" ]; then
  cp -R editors/vscode/node_modules "$E/node_modules"
else
  ( cd "$E" && npm ci --omit=dev --ignore-scripts --no-audit --no-fund ) > "$W/npm.log" 2>&1 \
    || { tail -12 "$W/npm.log"; echo "release-vsix: FAIL — npm ci"; exit 1; }
fi
# the packer: named, or the one this version of the script was written with
VSCE="${VSCE:-npx --yes @vscode/vsce@3.9.2}"

pack() { # target ("" for none) -> $DIR/dsssl-<v>[-<target>].vsix
  local target="$1" name="dsssl-$V${1:+-$1}.vsix"
  # shellcheck disable=SC2086
  ( cd "$E" && $VSCE package ${target:+--target "$target"} -o "$DIR/$name" ) > "$W/vsce.log" 2>&1 \
    || { tail -12 "$W/vsce.log"; echo "release-vsix: FAIL — packing $name"; exit 1; }
  ( cd "$DIR" && { command -v sha256sum > /dev/null 2>&1 && sha256sum "$name" || shasum -a 256 "$name"; } \
      | sed 's/^\([0-9a-f]*\) \*/\1  /' > "$name.sha256" )
  echo "release-vsix: $name ($(du -h "$DIR/$name" | cut -f1))"
}

made=0
for pair in darwin-arm64:darwin-arm64 darwin-x86_64:darwin-x64 linux-x86_64:linux-x64 linux-aarch64:linux-arm64 windows-x86_64:win32-x64 windows-arm64:win32-arm64; do
  system="${pair%%:*}"; target="${pair##*:}"
  archive="$(ls "$DIR" | grep -E "^dazzle-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9a-f]+-$system\.(tar\.gz|zip)\$" | sort | tail -1 || true)"
  if [ -z "$archive" ]; then echo "release-vsix: no archive for $system here: no package for $target"; continue; fi
  X="$W/x-$system"
  mkdir -p "$X"
  case "$archive" in
    *.zip) ( cd "$X" && unzip -q "$DIR/$archive" ) ;;
    *)     tar -xzf "$DIR/$archive" -C "$X" ;;
  esac
  from="$X/${archive%.tar.gz}"; from="${from%.zip}"
  exe=""; case "$system" in windows-*) exe=.exe ;; esac
  rm -rf "$E/bin"
  mkdir -p "$E/bin"
  for f in "dssslls$exe" "dazzle$exe" xml.dcl; do
    [ -f "$from/$f" ] || { echo "release-vsix: FAIL — $archive holds no $f"; exit 1; }
    cp "$from/$f" "$E/bin/"
  done
  [ -n "$exe" ] || chmod 755 "$E/bin/dssslls" "$E/bin/dazzle"
  pack "$target"
  # what was packed is what lay there: the program, and as a program
  listing="$(unzip -Z "$DIR/dsssl-$V-$target.vsix" 2> /dev/null || true)"
  # (not grep -q: it leaves at its first line, and the listing's writer
  # then says "Broken pipe" into the log)
  echo "$listing" | grep "extension/bin/dssslls$exe\$" > /dev/null || { echo "release-vsix: FAIL — dsssl-$V-$target.vsix holds no bin/dssslls$exe"; exit 1; }
  if [ -z "$exe" ]; then
    echo "$listing" | grep "extension/bin/dssslls\$" | grep '^-rwx' > /dev/null || { echo "release-vsix: FAIL — bin/dssslls is not a program in dsssl-$V-$target.vsix"; exit 1; }
  fi
  made=$((made + 1))
done
rm -rf "$E/bin"
pack ""
echo "release-vsix: OK — $made packages with their programs and one without, in $DIR"
