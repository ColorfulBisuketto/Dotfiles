#!/usr/bin/env bash
# vim: ts=2 sw=2 et

set -o pipefail
set -o errexit

FILE=$1
SHA=$2

REGEX="--?h(elp)?"

if [[ $1 =~ $REGEX || -z $FILE || -z $SHA ]]; then
  echo "Usage: $(basename "$0") <FILE> <SHA256>"
  exit 0
fi

echo "$SHA $FILE" | sha256sum -c
