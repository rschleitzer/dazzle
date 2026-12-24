# pack.sh <directory> -- a stand-in for a download: the engine on the PATH
# and two files, laid out and named as an archive of a release is, with
# its checksum beside it. Which system the archive must be named for is
# asked of the installation script, which says what it found missing.
set -e
mkdir -p "$1"
system="$(sh install.sh --from "$1" 2>&1 |
  sed -n 's/.*no archive for \([^ ]*\) lies in.*/\1/p')"
name="dazzle-2026-01-31-0123abc-$system"
mkdir -p "packing/$name"
cp "$(command -v dazzle)" "packing/$name/dazzle"
cp xml.dcl "packing/$name/xml.dcl"
echo "dazzle 0.0.0 2026-01-31 0123abc for $system" > "packing/$name/VERSION"
tar -czf "$1/$name.tar.gz" -C packing "$name"
rm -r packing
cd "$1"
if command -v sha256sum > /dev/null
then sha256sum "$name.tar.gz"
else shasum -a 256 "$name.tar.gz"
fi > "$name.tar.gz.sha256"
