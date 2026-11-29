#!/usr/bin/env bash

set -o pipefail
set -o errexit

FILE=$1
SHA=$2

if [[ $1 =~ "--?[hH].*" || -z $FILE || -z $SHA ]]; then
  echo "Usage: $0 <FILE> <SHA256>"
  exit 0
fi

echo "$SHA $FILE" | sha256sum -c
