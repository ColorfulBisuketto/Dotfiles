#!/usr/bin/env bash
# vim: ts=2 sw=2 et
#
# Standard rsync command to back up your steam linrary
# Made by Me (https://github.com/ColorfulBisuketto)

set -e

if [[ $1 =~ -{0,2}[hH](elp)? ]]; then
  echo "Usage: $(basename "$0") <SOURCE> <DESTINATION>"
  exit 0
fi

SRC="$1"
DEST="$2"

if [[ -z $SRC || ! -d $SRC ]]; then
  echo "Error: source must be a valid directory" >&2
  exit 1
fi

if [[ -z $DEST || ! -d $DEST ]]; then
  echo "Error: destination must be a valid directory" >&2
  exit 1
fi

rsync -aHAX --numeric-ids --delete --info=progress2 \
  --exclude='steamapps/downloading/' \
  --exclude='steamapps/temp/' \
  --exclude='steamapps/shadercache/' \
  "$SRC" "$DEST"

exit 0
