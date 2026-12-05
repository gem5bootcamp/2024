#!/bin/bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
name=x86-ubuntu-gpu-ml-isca
archive="$name.gz"
image="/tmp/$name"

# General-labs Codespaces have no GPU archive until it is requested.
if [ ! -f "$archive" ] && [ ! -f "$image" ]; then
  exit 0
fi

exec 8>"$image.lock"
flock 8
if [ ! -f "$image" ]; then
  temporary=$(mktemp "$image.XXXXXXXX")
  trap 'rm -f -- "$temporary"' EXIT
  gzip -dc -- "$archive" > "$temporary"
  mv -- "$temporary" "$image"
fi

if [ ! -e "$name" ] && [ ! -L "$name" ]; then
  ln -s -- "$image" "$name"
fi
