# at-home.sh [options] -- install.sh as a user whose home directory is
# ./home runs it, so that nothing of this machine's is touched; and what
# differs from machine to machine is taken out of what the script says:
# the directory all this happens in, the system's name, the version.
HOME="$PWD/home" SHELL=/bin/sh sh install.sh "$@" 2>&1 | sed -E \
  -e "s|$PWD/||g" \
  -e 's/(darwin|linux)-(arm64|x86_64|aarch64)/SYSTEM/g' \
  -e 's/version "[^"]*"/version "..."/'
